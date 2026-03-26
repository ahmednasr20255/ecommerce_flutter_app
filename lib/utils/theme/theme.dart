import 'package:flutter/material.dart';


import 'app_colors.dart';
import 'text_theme.dart';

/// Light theme configuration for the app.
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColorsLight.primary,
  scaffoldBackgroundColor: AppColorsLight.scaffoldBackground,
  colorScheme: const ColorScheme.light(
    primary: AppColorsLight.primary,
    secondary: Color(0xFF00BFA6),
  ),
  textTheme: AppTextThemes.poppins(
    headlineColor: AppColorsLight.textPrimary,
    titleColor: AppColorsLight.textPrimary,
    bodyLargeColor: AppColorsLight.textPrimary,
    bodyMediumColor: AppColorsLight.textSecondary,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColorsLight.background,
    foregroundColor: AppColorsLight.textPrimary,
    elevation: 0,
    centerTitle: true,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColorsLight.background,
    modalBackgroundColor: AppColorsLight.background,
  ),
  checkboxTheme: CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
    ),
    fillColor: WidgetStateProperty.resolveWith<Color?>(
      (states) {
        if (states.contains(WidgetState.selected)) {
          return AppColorsLight.checkboxFill;
        }
        return AppColorsLight.inputFill;
      },
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColorsLight.inputFill,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsLight.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsLight.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsLight.primary, width: 1.6),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: AppColorsLight.chipBackground,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: const BorderSide(color: AppColorsLight.border),
    ),
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColorsLight.textPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColorsLight.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColorsLight.primary,
      side: const BorderSide(color: AppColorsLight.primary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
);

/// Dark theme configuration for the app.
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: AppColorsDark.primary,
  scaffoldBackgroundColor: AppColorsDark.scaffoldBackground,
  colorScheme: const ColorScheme.dark(
    primary: AppColorsDark.primary,
    secondary: Color(0xFF00E5FF),
  ),
  textTheme: AppTextThemes.poppins(
    headlineColor: AppColorsDark.textPrimary,
    titleColor: AppColorsDark.textPrimary,
    bodyLargeColor: AppColorsDark.textPrimary,
    bodyMediumColor: AppColorsDark.textSecondary,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColorsDark.background,
    foregroundColor: AppColorsDark.textPrimary,
    elevation: 0,
    centerTitle: true,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColorsDark.background,
    modalBackgroundColor: AppColorsDark.background,
  ),
  checkboxTheme: CheckboxThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
    ),
    fillColor: WidgetStateProperty.resolveWith<Color?>(
      (states) {
        if (states.contains(WidgetState.selected)) {
          return AppColorsDark.checkboxFill;
        }
        return AppColorsDark.inputFill;
      },
    ),
    checkColor: WidgetStateProperty.all(Colors.white),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColorsDark.inputFill,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 12,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsDark.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsDark.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColorsDark.primary, width: 1.6),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: AppColorsDark.chipBackground,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
      side: const BorderSide(color: AppColorsDark.border),
    ),
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColorsDark.textPrimary,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColorsDark.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColorsDark.primary,
      side: const BorderSide(color: AppColorsDark.primary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
);

