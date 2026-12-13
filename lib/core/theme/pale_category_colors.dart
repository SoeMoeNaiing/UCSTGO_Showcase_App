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
