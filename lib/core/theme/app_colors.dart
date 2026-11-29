import 'package:flutter/material.dart';

abstract final class AppColors {
  // Bright exhibition showcase daylight bento palette
  static const Color canvas = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFF1F5F9);
  static const Color borderSubtle = Color(0xFFE2E8F0);
  static const Color borderAccent = Color(0xFF93C5FD);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  // Semantic & showcase accents
  static const Color electricCyan = Color(0xFF0284C7);
  static const Color royalCobalt = Color(0xFF2563EB);
  static const Color acidLime = Color(0xFF059669);
  static const Color emeraldPop = Color(0xFF059669);
  static const Color solarGold = Color(0xFFD97706);
  static const Color amberStar = Color(0xFFD97706);
  static const Color coralAlert = Color(0xFFE11D48);

  // Compatibility aliases for existing screens & tests
  static const Color voidBlack = canvas;
  static const Color surfaceDark = surface;
  static const Color hyperCoral = coralAlert;
  static const Color gridLine = borderSubtle;
}
