import '../core/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum KioskEmotion {
  mindBlown(
    keyName: 'mind_blown',
    label: 'MIND BLOWN',
    assetUrl: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f92f/512.webp',
    accent: AppColors.royalCobalt,
    scoreWeight: 5,
  ),
  lovedIt(
    keyName: 'loved_it',
    label: 'LOVED IT',
    assetUrl: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f60d/512.webp',
    accent: AppColors.emeraldPop,
    scoreWeight: 5,
  ),
  impressed(
    keyName: 'impressed',
    label: 'IMPRESSED',
    assetUrl: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f929/512.webp',
    accent: AppColors.royalCobalt,
    scoreWeight: 4,
  ),
  inspired(
    keyName: 'inspired',
    label: 'INSPIRED',
    assetUrl: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f4a1/512.webp',
    accent: AppColors.amberStar,
    scoreWeight: 4,
  ),
  curious(
    keyName: 'curious',
    label: 'CURIOUS',
    assetUrl: 'https://fonts.gstatic.com/s/e/notoemoji/latest/1f914/512.webp',
    accent: AppColors.royalCobalt,
    scoreWeight: 3,
  );

  const KioskEmotion({
    required this.keyName,
    required this.label,
    required this.assetUrl,
    required this.accent,
    required this.scoreWeight,
  });

  final String keyName;
  final String label;
  final String assetUrl;
  final Color accent;
  final int scoreWeight;
}

const List<String> kQuickFeedbackTags = [
  'GREAT UI',
  'REAL-WORLD IMPACT',
  'SMOOTH DEMO',
  'CREATIVE IDEA',
];
