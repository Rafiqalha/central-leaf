import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/bounding_box_calculator.dart';
import '../../../shared/glass_card.dart';

class AnalysisResultScreen extends StatelessWidget {
  final String imagePath;
  final Map<String, dynamic> apiResponse;

  const AnalysisResultScreen({
    super.key,
    required this.imagePath,
    required this.apiResponse,
  });

  @override
  Widget build(BuildContext context) {
    final detections = apiResponse['detections'] as List<dynamic>? ?? [];
    final prediction = apiResponse['prediction'] ?? 'Unknown';
    final confidence = apiResponse['confidence'] ?? '0%';
    final message = apiResponse['message'] ?? '';
    final severity = _getSeverity(prediction, confidence);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image + bounding boxes
          Positioned.fill(
            child: _buildImageWithBoxes(detections),
          ),
          // Gradient overlay
          Positioned(
            left: 0, right: 0, bottom: 0,
            height: MediaQuery.of(context).size.height * 0.55,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background.withValues(alpha: 0.95), AppColors.background],
                ),
              ),
            ),
          ),
          // Back button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                  child: const Icon(LucideIcons.arrowLeft, color: Colors.white, size: 22),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 300.ms),
          // Result card
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildResultPanel(context, prediction, confidence, message, severity),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWithBoxes(List<dynamic> detections) {
    return FutureBuilder<Size>(
      future: _getImageSize(imagePath),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Image.file(File(imagePath), fit: BoxFit.cover);
        final imageSize = snapshot.data!;
        return LayoutBuilder(
          builder: (context, constraints) {
            final renderSize = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(imagePath), fit: BoxFit.fill),
                ...detections.map((d) {
                  final box = d['box'] as List<dynamic>;
                  final rect = BoundingBoxCalculator.getRect(box, imageSize, renderSize);
                  final conf = d['confidence'] as num;
                  final color = _boxColor(conf.toDouble());
                  return Positioned(
                    left: rect.left, top: rect.top, width: rect.width, height: rect.height,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: color, width: 2.5),
                        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12)],
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          color: color,
                          child: Text(
                            '${(conf * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.95, 0.95));
                }),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildResultPanel(BuildContext context, String prediction, String confidence, String message, _Severity severity) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Severity + confidence
            Row(children: [
              _severityChip(severity),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(confidence, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ]).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 12),
            // Disease name
            Text(prediction, style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800))
                .animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(message, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
            ],
            const SizedBox(height: 20),
            // AI Recommendation
            if (prediction != 'Daun Sehat' && prediction != 'healthy')
              _buildRecommendation(prediction).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
            const SizedBox(height: 20),
            // Actions
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/dashboard'),
                  icon: const Icon(LucideIcons.home, size: 18),
                  label: const Text('Dashboard'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/scanner'),
                  icon: const Icon(LucideIcons.scan, size: 18),
                  label: const Text('Scan Again'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(color: AppColors.surfaceLight),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ]).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendation(String disease) {
    final steps = _getTreatmentSteps(disease);
    return GlassCard(
      borderColor: AppColors.warning.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(LucideIcons.shieldCheck, color: AppColors.accent, size: 18),
            const SizedBox(width: 8),
            const Text('AI Recommendation', style: TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20, height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w800))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(e.value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.3))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _severityChip(_Severity sev) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: sev.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sev.color.withValues(alpha: 0.3)),
      ),
      child: Text(sev.label, style: TextStyle(color: sev.color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Color _boxColor(double conf) {
    if (conf >= 0.7) return AppColors.danger;
    if (conf >= 0.4) return AppColors.warning;
    return AppColors.healthy;
  }

  _Severity _getSeverity(String prediction, String confidence) {
    if (prediction == 'Daun Sehat' || prediction == 'healthy') {
      return _Severity('Healthy', AppColors.healthy);
    }
    final confNum = double.tryParse(confidence.replaceAll('%', '')) ?? 0;
    if (confNum >= 80) return _Severity('High Severity', AppColors.danger);
    if (confNum >= 50) return _Severity('Medium Risk', AppColors.warning);
    return _Severity('Low Risk', AppColors.healthy);
  }

  List<String> _getTreatmentSteps(String disease) {
    final d = disease.toLowerCase();
    if (d.contains('downy') || d.contains('embun bulu')) {
      return ['Reduce humidity below 60% immediately', 'Apply Mancozeb or Propineb fungicide', 'Improve air circulation in the greenhouse'];
    }
    if (d.contains('powdery') || d.contains('embun tepung')) {
      return ['Apply Difenoconazole-based fungicide', 'Remove heavily infected leaves', 'Avoid overhead watering'];
    }
    if (d.contains('mosaic') || d.contains('mosaik')) {
      return ['Remove and destroy infected plants', 'Control aphid vectors with insecticide', 'Disinfect tools between plants'];
    }
    return ['Isolate affected plants from healthy ones', 'Consult local agricultural extension officer', 'Document and monitor spread pattern'];
  }

  Future<Size> _getImageSize(String path) async {
    final completer = Completer<Size>();
    FileImage(File(path)).resolve(const ImageConfiguration()).addListener(
      ImageStreamListener((info, _) => completer.complete(
        Size(info.image.width.toDouble(), info.image.height.toDouble()),
      )),
    );
    return completer.future;
  }
}

class _Severity {
  final String label;
  final Color color;
  _Severity(this.label, this.color);
}
