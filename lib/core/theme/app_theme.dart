import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData material(Brightness b, [String? fontFamily]) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: b,
      secondary: AppColors.gold,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.forest,
        foregroundColor: AppColors.gold,
        centerTitle: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.forest,
        indicatorColor: AppColors.emerald,
        labelTextStyle: WidgetStateProperty.all(
            const TextStyle(color: AppColors.goldLight, fontSize: 12)),
        iconTheme: WidgetStateProperty.all(
            const IconThemeData(color: AppColors.goldLight)),
      ),
    );
  }
}

class AppDims {
  static const double radius = 18;
  static const double gap = 12;
}
