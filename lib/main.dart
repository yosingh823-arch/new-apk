import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'services/ai_image_service.dart';

void main() {
  runApp(const StudentApp());
}

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF123047);
    return MaterialApp(
      title: 'Exam app (students)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: const Color(0xFF19A89A),
          surface: const Color(0xFFF7F9FC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = ImagePicker();
  final _aiService = AiImageService();

  XFile? _selectedImage;
  ProcessedImage? _result;
  String? _error;
  bool _isProcessing = false;

  Future<void> _chooseImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2400,
      );
      if (image == null || !mounted) return;

      setState(() {
        _selectedImage = image;
        _result = null;
        _error = null;
        _isProcessing = true;
      });

      final result = await _aiService.processAndUpload(image);
      if (!mounted) return;
      setState(() {
        _result = result;
        _isProcessing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              sliver: SliverList.list(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 22),
                  _buildWelcomeCard(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Image assistant', 'Choose an image to begin'),
                  const SizedBox(height: 12),
                  _buildPickerActions(),
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 20),
                    _buildSelectedImage(),
                  ],
                  if (_isProcessing) ...[
                    const SizedBox(height: 18),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text(
                      'Analyzing your image and preparing the replacement…',
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    _buildErrorCard(_error!),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 20),
                    _buildResultCard(_result!),
                  ],
                  const SizedBox(height: 30),
                  _buildSectionTitle('Quick guide', 'The original app’s workflow'),
                  const SizedBox(height: 12),
                  _buildGuideCard(
                    'Take a photo',
                    'Capture a clear image from your camera.',
                    'assets/Take-pics.jpeg',
                    Icons.camera_alt_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildGuideCard(
                    'Scan a QR code',
                    'Use the QR workflow available in the original app.',
                    'assets/Scan_QR.jpeg',
                    Icons.qr_code_2,
                  ),
                  const SizedBox(height: 10),
                  _buildGuideCard(
                    'Mark attendance',
                    'Continue with the attendance flow as it is rebuilt.',
                    'assets/mark-attendance.jpeg',
                    Icons.fact_check_outlined,
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Image.asset(
                      'assets/logo-footer.png',
                      height: 30,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text(
                        'BITS student app',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Image.asset(
            'assets/logo-header.png',
            height: 44,
            alignment: Alignment.centerLeft,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'BITS',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const CircleAvatar(
          radius: 21,
          backgroundColor: Color(0xFFE7F2F1),
          child: Icon(Icons.person_outline, color: Color(0xFF123047)),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF123047), Color(0xFF1E6171)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x22123047), blurRadius: 22, offset: Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hello, student',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your learning\nworkspace',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Capture an image to get started.',
                  style: TextStyle(color: Colors.white.withAlpha(199)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/bits-logo.png',
            width: 76,
            height: 76,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.auto_awesome,
              size: 66,
              color: Color(0xFFB8E7DD),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(color: Colors.blueGrey.shade600)),
      ],
    );
  }

  Widget _buildPickerActions() {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _isProcessing ? null : () => _chooseImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take photo'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isProcessing ? null : () => _chooseImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose image'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.file(
        File(_selectedImage!.path),
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD7B5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF9B4D00)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF713900)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(ProcessedImage result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E9EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Generated image',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              result.imageBytes,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 14),
          const Text('Answer', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(result.answer),
          const SizedBox(height: 12),
          SelectableText(
            'Uploaded: ${result.uploadUrl}',
            style: const TextStyle(color: Color(0xFF14786F), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard(String title, String detail, String asset, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7EDF2)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              asset,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 64,
                height: 64,
                color: const Color(0xFFE7F2F1),
                child: Icon(icon, color: const Color(0xFF123047)),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.blueGrey),
        ],
      ),
    );
  }
}
