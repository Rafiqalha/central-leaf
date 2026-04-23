import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Circular gauge widget displaying the Greenhouse Health Score (0–100%).
/// Uses CustomPainter for a premium gradient arc with glow effect.
class HealthGauge extends StatelessWidget {
  final double score;
  final double size;

  const HealthGauge({
    super.key,
    required this.score,
    this.size = 180,
  });

  Color get _statusColor {
    if (score >= 75) return AppColors.healthy;
    if (score >= 50) return AppColors.warning;
    return AppColors.danger;
  }

  String get _statusLabel {
    if (score >= 75) return 'Excellent';
    if (score >= 50) return 'Attention';
    return 'Critical';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow behind the arc
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _statusColor.withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
          // The gauge arc
          CustomPaint(
            size: Size(size, size),
            painter: _GaugePainter(
              score: score,
              statusColor: _statusColor,
            ),
          ),
          // Center text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${score.toInt()}%',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _statusLabel,
                style: TextStyle(
                  color: _statusColor,
                  fontSize: size * 0.08,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double score;
  final Color statusColor;

  _GaugePainter({required this.score, required this.statusColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;
    const startAngle = math.pi * 0.75;
    const totalSweep = math.pi * 1.5;
    final sweepAngle = totalSweep * (score / 100).clamp(0.0, 1.0);

    // Track (background arc)
    final trackPaint = Paint()
      ..color = AppColors.surfaceLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      trackPaint,
    );

    // Progress arc with gradient
    if (score > 0) {
      final progressPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: [
            statusColor.withValues(alpha: 0.4),
            statusColor,
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );

      // End dot glow
      final endAngle = startAngle + sweepAngle;
      final dotCenter = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      canvas.drawCircle(
        dotCenter,
        8,
        Paint()
          ..color = statusColor.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(
        dotCenter,
        5,
        Paint()..color = statusColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.statusColor != statusColor;
}
