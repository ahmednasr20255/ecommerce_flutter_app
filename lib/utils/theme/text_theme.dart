import 'package:flutter/material.dart';

/// Text theme definitions using the Poppins font.
///
/// Note: This sets `fontFamily: 'Poppins'`. Ensure the font is declared in
/// `pubspec.yaml` if you want Flutter to bundle the font at build time.
class AppTextThemes {
  static TextTheme poppins({
    required Color headlineColor,
    required Color titleColor,
    required Color bodyLargeColor,
    required Color bodyMediumColor,
  }) {
    const String fontFamily = 'Poppins';

    return TextTheme(
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.15,
        color: headlineColor,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: titleColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: bodyLargeColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: bodyMediumColor,
      ),
    );
  }
}

