import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ProcessedImage {
  const ProcessedImage({
    required this.answer,
    required this.imageBytes,
    required this.uploadUrl,
  });

  final String answer;
  final Uint8List imageBytes;
  final String uploadUrl;
}

class AiImageService {
  AiImageService({http.Client? client}) : _client = client ?? http.Client();

  static const _backendUrl = String.fromEnvironment('AI_BACKEND_URL');
  final http.Client _client;

  Future<ProcessedImage> processAndUpload(XFile source) async {
    if (_backendUrl.isEmpty) {
      throw StateError(
        'AI_BACKEND_URL is not configured. Set it to your backend URL when building the app.',
      );
    }

    final baseUri = Uri.parse(_backendUrl);
    final analyzeUri = baseUri.resolve('/v1/answer-image');
    final analyzeRequest = http.MultipartRequest('POST', analyzeUri)
      ..files.add(await http.MultipartFile.fromPath('image', source.path));

    final analyzeResponse = await _send(analyzeRequest);
    final answer = analyzeResponse['answer'];
    final encodedImage = analyzeResponse['editedImageBase64'];
    if (answer is! String || encodedImage is! String) {
      throw const FormatException(
        'The backend must return string fields "answer" and "editedImageBase64".',
      );
    }

    final imageBytes = base64Decode(encodedImage);
    final uploadRequest = http.MultipartRequest(
      'POST',
      baseUri.resolve('/v1/uploads'),
    )..files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'answer-${DateTime.now().millisecondsSinceEpoch}.png',
        ),
      );

    final uploadResponse = await _send(uploadRequest);
    final uploadUrl = uploadResponse['url'];
    if (uploadUrl is! String || uploadUrl.isEmpty) {
      throw const FormatException(
        'The upload endpoint must return a non-empty string field "url".',
      );
    }

    return ProcessedImage(
      answer: answer,
      imageBytes: imageBytes,
      uploadUrl: uploadUrl,
    );
  }

  Future<Map<String, dynamic>> _send(http.MultipartRequest request) async {
    final streamed = await _client.send(request).timeout(
      const Duration(minutes: 2),
    );
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Backend request failed (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The backend response must be a JSON object.');
    }
    return decoded;
  }
}

class HttpException implements Exception {
  const HttpException(this.message);

  final String message;

  @override
  String toString() => message;
}
