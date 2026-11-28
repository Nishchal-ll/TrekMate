import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography and shared shadow tokens for Celtic Trekking.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayHero = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
    height: 1.15,
    letterSpacing: -0.6,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
    letterSpacing: -0.3,
  );

  static const TextStyle pageTitle = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
    letterSpacing: -0.3,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    color: AppColors.muted,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 13,
    color: AppColors.muted,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: AppColors.cardShadow,
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
