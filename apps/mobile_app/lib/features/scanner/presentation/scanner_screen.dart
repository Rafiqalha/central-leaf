import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/network/http_client.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isAnalyzing = false;
  late AnimationController _animCtrl;
  late Animation<double> _laser;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _laser = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut));
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    _controller = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
    try {
      await _controller!.initialize();
      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (!_controller!.value.isInitialized || _isAnalyzing) return;
    setState(() => _isAnalyzing = true);
    try {
      final photo = await _controller!.takePicture();
      final response = await HttpClient().uploadImageForPrediction(photo.path);
      if (mounted) {
        context.pushReplacement('/result', extra: {
          'imagePath': photo.path,
          'apiResponse': response,
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),
          if (_isAnalyzing) _analyzingOverlay() else _scannerOverlay(),
        ],
      ),
    );
  }

  Widget _analyzingOverlay() {
    return Container(
      color: AppColors.background.withValues(alpha: 0.92),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 72, width: 72,
              child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 4),
            ),
            const SizedBox(height: 24),
            const Text('AI Analyzing...', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Scanning leaf for disease patterns', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _scannerOverlay() {
    final sz = MediaQuery.of(context).size.width * 0.65;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _btn(LucideIcons.arrowLeft, () => context.pop()),
                _statusBadge(),
                _btn(LucideIcons.zap, () {}),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms),
          Expanded(
            child: Center(
              child: AnimatedBuilder(
                animation: _laser,
                builder: (context, _) {
                  return SizedBox(
                    width: sz, height: sz,
                    child: Stack(
                      children: [
                        ..._corners(sz),
                        Positioned(
                          top: sz * _laser.value,
                          left: 8, right: 8,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                AppColors.accent.withValues(alpha: 0.0),
                                AppColors.accent,
                                AppColors.accent.withValues(alpha: 0.0),
                              ]),
                              boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.5), blurRadius: 12, spreadRadius: 2)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Text('Position the melon leaf within the frame',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: GestureDetector(
              onTap: _capture,
              child: Container(
                height: 76, width: 76,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 3)),
                child: Center(
                  child: Container(
                    height: 60, width: 60,
                    decoration: BoxDecoration(
                      color: AppColors.accent, shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.4), blurRadius: 20)],
                    ),
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        const Text('AI Ready', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  List<Widget> _corners(double sz) {
    const l = 28.0, t = 3.0;
    const c = AppColors.accent;
    Widget c2(Alignment a) {
      return Positioned(
        top: a == Alignment.topLeft || a == Alignment.topRight ? 0 : null,
        bottom: a == Alignment.bottomLeft || a == Alignment.bottomRight ? 0 : null,
        left: a == Alignment.topLeft || a == Alignment.bottomLeft ? 0 : null,
        right: a == Alignment.topRight || a == Alignment.bottomRight ? 0 : null,
        child: Container(width: l, height: l, decoration: BoxDecoration(border: Border(
          top: (a == Alignment.topLeft || a == Alignment.topRight) ? const BorderSide(color: c, width: t) : BorderSide.none,
          bottom: (a == Alignment.bottomLeft || a == Alignment.bottomRight) ? const BorderSide(color: c, width: t) : BorderSide.none,
          left: (a == Alignment.topLeft || a == Alignment.bottomLeft) ? const BorderSide(color: c, width: t) : BorderSide.none,
          right: (a == Alignment.topRight || a == Alignment.bottomRight) ? const BorderSide(color: c, width: t) : BorderSide.none,
        ))),
      );
    }
    return [c2(Alignment.topLeft), c2(Alignment.topRight), c2(Alignment.bottomLeft), c2(Alignment.bottomRight)];
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
