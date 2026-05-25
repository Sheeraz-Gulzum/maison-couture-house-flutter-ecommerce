import 'package:flutter/material.dart';

class AppColors {
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF4E4C1);
  static const Color dark = Color(0xFF1A1A1A);
  static const Color grey = Color(0xFF6B6B6B);
  static const Color greyLight = Color(0xFFB8B8B8);
  static const Color cream = Color(0xFFF5F1E8);
  static const Color border = Color(0xFFE8E3D8);
  static const Color white = Colors.white;
  static const Color background = Color(0xFFF5F1E8);
  static const Color cardBg = Color(0x99FFFFFF);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFF4E4C1)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient goldGradientReverse = LinearGradient(
    colors: [Color(0xFFF4E4C1), Color(0xFFD4AF37)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFFE8E3D8), Colors.white, Color(0xFFF5F1E8)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class AppTextStyles {
  static const String cormorant = 'Cormorant Garamond';
  static const String montserrat = 'Montserrat';

  static TextStyle display({
    Color color = AppColors.dark,
    double size = 28,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 4,
  }) =>
      TextStyle(
        fontFamily: cormorant,
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: 1.5,
      );

  static TextStyle heading({
    Color color = AppColors.dark,
    double size = 20,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 3,
  }) =>
      TextStyle(
        fontFamily: montserrat,
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: 1.5,
      );

  static TextStyle body({
    Color color = AppColors.dark,
    double size = 13,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: montserrat,
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: 1.5,
      );

  static TextStyle label({
    Color color = AppColors.grey,
    double size = 11,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 2,
  }) =>
      TextStyle(
        fontFamily: montserrat,
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: 1.5,
      );

  static TextStyle price({
    Color color = AppColors.dark,
    double size = 18,
    FontWeight weight = FontWeight.w600,
  }) =>
      TextStyle(
        fontFamily: montserrat,
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: 1.5,
      );

  static TextStyle button({
    Color color = AppColors.dark,
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 2,
  }) =>
      TextStyle(
        fontFamily: montserrat,
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: 1.5,
      );
}

class AppDecorations {
  static BoxDecoration card({
    double borderRadius = 20,
    Color borderColor = AppColors.border,
  }) =>
      BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      );

  static BoxDecoration inputField() => BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      );

  static BoxDecoration goldButton() => BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66D4AF37),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      );
}
