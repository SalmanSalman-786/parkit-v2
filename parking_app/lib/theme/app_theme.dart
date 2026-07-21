import 'package:flutter/material.dart';

class AppTheme {
  // Backgrounds
  static const Color bgDark = Color(0xFF050816);
  static const Color bgSecondary = Color(0xFF09142B);
  static const Color bgAccent = Color(0xFF111C44);

  // Cards
  static const Color cardDark = Color(0xFF121826);
  static const Color cardLight = Color(0xFF182235);

  // Accent Colors
  static const Color cyan = Color(0xFF00D4FF);
  static const Color blue = Color(0xFF3A7BFF);
  static const Color purple = Color(0xFF7B61FF);

  // Text
  static const Color white = Colors.white;
  static const Color textGrey = Color(0xFF8C97B5);

  // Main App Gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      bgDark,
      bgSecondary,
      bgAccent,
    ],
  );

  // Premium Button Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      cyan,
      purple,
    ],
  );

  // Dashboard Card Gradient
  static const LinearGradient dashboardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF11204D),
      Color(0xFF1C3F89),
      Color(0xFF00D4FF),
    ],
  );
}