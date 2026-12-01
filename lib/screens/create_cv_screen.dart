import 'dart:async';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../services/api_service.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_container.dart';

class CreateCVScreen extends StatefulWidget {
  const CreateCVScreen({super.key});

  @override
  State<CreateCVScreen> createState() => _CreateCVScreenState();
}

class _CreateCVScreenState extends State<CreateCVScreen> {
  final TextEditingController _urlController = TextEditingController();
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String? _errorMessage;

  Timer? _statusTimer;
  int _statusStepIndex = 0;
  int _elapsedSeconds = 0;

  static const List<String> _statusSteps = [
    'LinkedIn profili aliniyor...',
    'Iletisim bilgileri aliniyor...',
    'Deneyim bilgileri aliniyor...',
    'Egitim bilgileri aliniyor...',
    'Yetenekler ve ozet hazirlaniyor...',
    'CV yapisi olusturuluyor...',
  ];

  void _startStatusUpdates() {
    _statusTimer?.cancel();
    _statusStepIndex = 0;
    _elapsedSeconds = 0;

    _statusTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted || !_isLoading) {
        timer.cancel();
        return;
      }

      setState(() {
        _elapsedSeconds += 2;
        _statusStepIndex = (_statusStepIndex + 1) % _statusSteps.length;
      });
    });
  }

  void _stopStatusUpdates() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  Future<void> _handleSubmit() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    if (!url.contains('linkedin.com/in/')) {
      setState(() => _errorMessage = 'Gecerli bir LinkedIn profil URL\'si girin');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _startStatusUpdates();

    try {
      final result = await _apiService.processLinkedIn(url);
      if (result['status'] == 'success') {
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        setState(() => _errorMessage = result['message'] ?? 'Bir hata olustu');
      }
    } on TimeoutException {
      setState(() => _errorMessage = 'Islem zaman asimina ugradi. Lutfen tekrar deneyin.');
    } catch (e) {
      setState(() => _errorMessage = 'Baglanti hatasi: $e');
    } finally {
      _stopStatusUpdates();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _stopStatusUpdates();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Yeni CV Olustur', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GlassBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: kToolbarHeight + 40,
                  left: 24.0,
                  right: 24.0,
                  bottom: 24.0,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: GlassContainer(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LinkedIn ile Ice Aktar',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'LinkedIn profil URL\'nizi girin, gerisini yapay zeka halletsin.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            'LinkedIn URL',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 8),
                          GlassContainer(
                            opacity: 0.1,
                            child: TextField(
                              controller: _urlController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'https://www.linkedin.com/in/username',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                                prefixIcon: const Icon(
                                  FontAwesomeIcons.linkedin,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                errorText: _errorMessage,
                              ),
                              keyboardType: TextInputType.url,
                              onSubmitted: (_) => _handleSubmit(),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'CV Olustur',
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(FontAwesomeIcons.wandMagicSparkles, size: 16),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Text(
                              '*Profilinizin herkese acik oldugundan emin olun.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.6),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_isLoading)
              Container(
                color: Colors.black45,
                child: Center(
                  child: GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 16),
                        const Text(
                          'Profil Analiz Ediliyor...',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _statusSteps[_statusStepIndex],
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gecen sure: ${_elapsedSeconds}s',
                          style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
                        ),
                        if (_elapsedSeconds >= 20) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Sunucu yogun olabilir, islem devam ediyor...',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.65)),
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text(
                          'Bu islem 15-30 saniye surebilir.',
                          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
