import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0F4C81);
  static const Color accent = Color(0xFF1B75BC);
  static const Color background = Colors.white;

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, accent],
  );
}
