import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme/app_colors.dart';

enum AlertSeverity { info, warning, critical }

/// Smart alert banner with severity color coding.
class AlertBanner extends StatelessWidget {
  final String message;
  final AlertSeverity severity;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const AlertBanner({
    super.key,
    required this.message,
    this.severity = AlertSeverity.warning,
    this.onTap,
    this.onDismiss,
  });

  Color get _color {
    switch (severity) {
      case AlertSeverity.info:
        return AppColors.accent;
      case AlertSeverity.warning:
        return AppColors.warning;
      case AlertSeverity.critical:
        return AppColors.danger;
    }
  }

  IconData get _icon {
    switch (severity) {
      case AlertSeverity.info:
        return LucideIcons.info;
      case AlertSeverity.warning:
        return LucideIcons.alertTriangle;
      case AlertSeverity.critical:
        return LucideIcons.shieldAlert;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _color.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(_icon, color: _color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: _color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            if (onDismiss != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDismiss,
                child: Icon(LucideIcons.x, color: _color, size: 16),
              ),
            ] else ...[
              const SizedBox(width: 8),
              Icon(LucideIcons.chevronRight, color: _color, size: 16),
            ],
          ],
        ),
      ),
    );
  }
}
