import 'package:flutter/material.dart';

class C {
  C._();

  static const bgMain = Color(0xFF18181b);
  static const bgCard = Color(0xFF27272a);
  static const bgCardHover = Color(0xFF3f3f46);
  static const border = Color(0xFF3f3f46);

  static const textPrimary = Color(0xFFf4f4f5);
  static const textSecondary = Color(0xFFa1a1aa);

  static const blue = Color(0xFF38bdf8);
  static const orange = Color(0xFFfbbf24);
  static const green = Color(0xFF34d399);
  static const purple = Color(0xFFa78bfa);
  static const red = Color(0xFFf87171);

  static const accent = Color(0xFF6366f1);
  static const accentDark = Color(0xFF4338ca);

  static const radiusOuter = 16.0;
  static const radiusInner = 8.0;
  static const spaceSm = 8.0;
  static const spaceMd = 16.0;

  static Color priorityColor(int p) {
    switch (p) {
      case 3:
        return red;
      case 2:
        return orange;
      case 1:
        return purple;
      default:
        return green;
    }
  }

  static const projectColors = [
    0xFF6366f1,
    0xFFa78bfa,
    0xFF38bdf8,
    0xFF34d399,
    0xFFfbbf24,
    0xFFf87171,
    0xFFec4899,
    0xFF14b8a6,
    0xFF8b5cf6,
    0xFF06b6d4,
    0xFF6b7280,
    0xFF78716c,
  ];
}
