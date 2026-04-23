import 'package:flutter/material.dart';

/// Central Melon Design System — Dark Mode Color Palette
///
/// Inspired by premium AgTech SaaS dashboards.
/// Rule: Glass only for Hero + Insight cards. Solid surface for stats.
class AppColors {
  AppColors._();

  // ── Backgrounds (Dark Mode) ──
  static const Color background = Color(0xFF0A0F0D);
  static const Color surface = Color(0xFF111A16);
  static const Color surfaceLight = Color(0xFF1A2B23);

  // ── Primary Greens ──
  static const Color primary = Color(0xFF0B3D2E);
  static const Color primaryLight = Color(0xFF145A32);

  // ── Accent (Lime – the "pop" color) ──
  static const Color accent = Color(0xFFA3E635);
  static const Color accentDim = Color(0xFF6B9E1A);

  // ── Semantic Status ──
  static const Color healthy = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFACC15);
  static const Color danger = Color(0xFFEF4444);

  // ── Text Hierarchy ──
  static const Color textPrimary = Color(0xFFE8F5E9);
  static const Color textSecondary = Color(0xFF6B8F7B);
  static const Color textMuted = Color(0xFF3D5A4C);

  // ── Glass Effects ──
  static const Color glassBorder = Color(0x33A3E635);
  static const Color glassBackground = Color(0x14FFFFFF);
  static const Color glassShadow = Color(0x1A0B3D2E);
}
