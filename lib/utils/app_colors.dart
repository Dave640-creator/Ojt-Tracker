import 'package:flutter/material.dart';

class AppColors {
  static const gradientStart = Color(0xFF1E88E5);
  static const gradientEnd = Color(0xFF0D47A1);
  static const accent = Colors.lightBlueAccent;
  static const primary = Color(0xFF1565C0);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  static BoxDecoration get bgDecoration => const BoxDecoration(
        gradient: gradient,
      );
}
