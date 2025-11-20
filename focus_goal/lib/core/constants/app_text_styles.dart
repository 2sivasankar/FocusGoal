import 'package:flutter/material.dart';
import 'app_colors_light.dart';

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle body = TextStyle(
    fontSize: 16,
    color: AppColors.textSecondary,
  );

  static const TextStyle button = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.buttonText,
  );

  static const TextStyle link = TextStyle(
    fontSize: 16,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
    fontWeight: FontWeight.w600,
  );
}
