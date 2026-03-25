import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ---- backgrounds ----
  static const Color background = Color(0xFF060A10);
  static const Color surface = Color(0xFF0D1520);
  static const Color surfaceLight = Color(0xFF152030);
  static const Color cardBorder = Color(0xFF1A2A3A);

  // ---- brand / accent ----
  static const Color accent = Color(0xFF00D4FF);
  static const Color accentDim = Color(0xFF0099BB);

  // ---- semantic ----
  static const Color success = Color(0xFF00FF88);
  static const Color danger = Color(0xFFFF4757);
  static const Color warning = Color(0xFFFBBF24);

  // ---- text ----
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8899AA);
  static const Color textMuted = Color(0xFF556677);

  // ---- misc ----
  static const Color shimmerBase = Color(0xFF0D1520);
  static const Color shimmerHighlight = Color(0xFF1A2A3A);

  // ---- gradients ----
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF0088CC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF0D1520), Color(0xFF101D2D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
