import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Token warna yang mengikuti tema terang/gelap.
///
/// Dipakai supaya layar tidak hardcode `AppColors.background`/`surface` dan
/// tetap terbaca saat dark mode aktif.
extension AppThemeContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get appBackground =>
      isDarkMode ? AppColors.darkBackground : AppColors.background;

  Color get appSurface =>
      isDarkMode ? AppColors.darkSurface : AppColors.surface;

  Color get appTextPrimary =>
      isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;

  Color get appTextSecondary =>
      isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color get appBorder =>
      isDarkMode ? AppColors.darkBorder : AppColors.borderLight;

  Color get appPrimaryLight => isDarkMode
      ? AppColors.primary.withValues(alpha: 0.18)
      : AppColors.primaryLight;
}
