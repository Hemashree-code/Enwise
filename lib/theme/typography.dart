import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

class AppTypography {
  // Font families - using built-in font names only (no runtime HTTP fetch)
  static String? fontFamilyPrimary = 'Inter';
  static String? fontFamilySecondary = 'Work Sans';
  static String? fontFamilyRoboto = 'Roboto';

  // Font weights
  static const FontWeight fontWeightLight = FontWeight.w300;
  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;
  static const FontWeight fontWeightExtraBold = FontWeight.w800;

  // Helper to apply font family without using google_fonts (avoids network calls)
  static TextStyle _applyFamily(String? family, TextStyle base) {
    final fam = family ?? fontFamilyPrimary;
    return base.copyWith(fontFamily: fam);
  }

  // Base helper method
  static TextStyle _gfont({
    required String? family,
    required double size,
    required FontWeight weight,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    FontStyle? fontStyle,
  }) {
    final base = TextStyle(
      fontSize: size.sp,
      fontWeight: weight,
      color: color ?? AppColors.zinc100,
      letterSpacing: letterSpacing,
      height: height,
      decoration: decoration,
      decorationColor: decorationColor,
      fontStyle: fontStyle,
    );
    return _applyFamily(family, base);
  }

  // --- Typography Styles ---

  /// Dashboard headline - Largest text (e.g., page titles)
  static TextStyle dashBoardHeadline({
    double size = 38,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
    FontStyle? fontStyle,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
        fontStyle: fontStyle,
      );

  /// Headline - Large headings
  static TextStyle headline({
    double size = 30,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
    FontStyle? fontStyle,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilySecondary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
        fontStyle: fontStyle,
      );

  /// Display 1 - Section headers
  static TextStyle display1({
    double size = 28,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Display 2 - Subsection headers
  static TextStyle display2({
    double size = 24,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Display 3 - Medium headers
  static TextStyle display3({
    double size = 22,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
    FontStyle? fontStyle,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
        fontStyle: fontStyle,
      );

  /// Display 4 - Small headers
  static TextStyle display4({
    double size = 20,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Headline 1 - Card titles, list headers
  static TextStyle headline1({
    double size = 18,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Title - Standard titles
  static TextStyle title({
    double size = 16,
    FontWeight weight = fontWeightSemiBold,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Body - Main content text
  static TextStyle body({
    double size = 14,
    FontWeight weight = fontWeightRegular,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
    FontStyle? fontStyle,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
        fontStyle: fontStyle,
      );

  /// Body 1 - Smaller body text
  static TextStyle body1({
    double size = 12,
    FontWeight weight = fontWeightRegular,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Body 2 - Very small body text
  static TextStyle body2({
    double size = 10,
    FontWeight weight = fontWeightRegular,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Caption - Labels, hints
  static TextStyle caption({
    double size = 9,
    FontWeight weight = fontWeightMedium,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );

  /// Overline - Smallest text, labels
  static TextStyle overline({
    double size = 8,
    FontWeight weight = fontWeightMedium,
    Color? color,
    double? letterSpacing,
    double? height,
    TextDecoration? decoration,
    Color? decorationColor,
    String? fontFamily,
  }) =>
      _gfont(
        family: fontFamily ?? fontFamilyPrimary,
        size: size,
        weight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
        decoration: decoration,
        decorationColor: decorationColor,
      );
}


