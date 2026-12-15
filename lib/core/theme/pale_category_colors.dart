import 'package:flutter/material.dart';

/// Soft pastel colors for category-based visual separation.
/// Not too saturated — "pale" per user request.
const List<Color> kPaleCategoryColors = [
  Color(0xFF7DD3FC), // soft sky
  Color(0xFF86EFAC), // soft green
  Color(0xFFFCD34D), // soft amber
  Color(0xFFC4B5FD), // soft violet
  Color(0xFFFCA5A5), // soft coral
  Color(0xFFA7F3D0), // soft mint
];

/// Deterministically picks a pale color for a category name.
/// Same category always gets the same color (across sessions).
Color paleColorForCategory(String category) {
  if (category.trim().isEmpty) return kPaleCategoryColors[0];
  final idx = category.trim().hashCode.abs() % kPaleCategoryColors.length;
  return kPaleCategoryColors[idx];
}

/// Blend a sheet-provided accent color with white to make it pale.
/// 50% white = still recognizably the accent, but soft enough for
/// backgrounds and borders without overpowering the text.
Color paleFromAccent(Color accent) => Color.lerp(accent, Colors.white, 0.5)!;

/// Subtle 3-stop gradient from a pale color — same feel as the button
/// gradient (top-left → bottom-right) but per-category so the card
/// keeps its own hue. Used for category ranking cards.
LinearGradient paleGradient(Color pale) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      pale.withValues(alpha: 0.18),
      pale.withValues(alpha: 0.08),
      pale.withValues(alpha: 0.03),
    ],
    stops: const [0.0, 0.5, 1.0],
  );
}
