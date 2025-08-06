import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vestilo_app/widgets/app_colors.dart';

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.kCreamColor,
  primaryColor: AppColors.kDarkOlive,
  colorScheme: ColorScheme.light(
    primary: AppColors.kDarkOlive,
    secondary: AppColors.kWarmTan,
    surface: AppColors.kWhite,
    error: AppColors.kError,
    onPrimary: AppColors.kWhite,
    onSecondary: AppColors.kWhite,
    onSurface: AppColors.kBlack,
    onError: AppColors.kWhite,
  ),
  textTheme: GoogleFonts.interTextTheme(),
  // textTheme: const TextTheme(
  //   bodyLarge: TextStyle(color: AppColors.kBlack),
  //   bodyMedium: TextStyle(color: AppColors.kBlack),
  //   titleLarge: TextStyle(color: AppColors.kDarkOlive),
  //   titleMedium: TextStyle(color: AppColors.kDarkOlive),
  // ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.kCreamColor,
    foregroundColor: AppColors.kSageGray,
    elevation: 0,
    titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.kDarkOlive),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.kWarmTan,
      foregroundColor: AppColors.kWhite,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: AppColors.kDarkOlive)),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.kWhite,
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.kSageGray),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.kDarkOlive, width: 2),
    ),
    labelStyle: const TextStyle(color: AppColors.kEarthBrown),
  ),
  iconTheme: const IconThemeData(color: AppColors.kDarkOlive),
);
