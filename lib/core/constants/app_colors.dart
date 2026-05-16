import 'package:flutter/material.dart';

class AppColors {
  static const Color dotsColor = Color(0xFF4ED7F1);
  static const Color primaryColor = Color(0xFF4dffd2);
  static const Color backgroundColor = Color(0xFF4ED7F1);
  static const Color secondaryBackgroundColor = Color(0xFFFFFFFF);
  static const Color primaryText = Color(0xFF000000);
  static const Color secondaryText = Color(0xFF737373);
  static const Color buttons = Color(0xFF6FE6FC);
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF4ED7F1),
      Color(0xFFF5F7FA),
    ],
    stops: [
      0.05,
      1.0,
    ],
  );
}
