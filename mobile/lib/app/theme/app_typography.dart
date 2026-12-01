import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// SecondStitch typography hierarchy: DM Sans for general UI,
/// Cormorant Garamond serif for selected editorial headings.
abstract final class AppTypography {
  static TextStyle brandWordmark({double size = 21}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
        letterSpacing: -0.4,
      );

  static TextStyle brandTagline({double size = 8.5}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
        letterSpacing: 1.1,
      );

  static TextStyle editorialDisplay({double size = 29, Color? color}) =>
      GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.08,
        color: color ?? AppColors.primaryText,
        letterSpacing: -0.3,
      );

  static TextStyle pageTitle({double size = 28}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.15,
        color: AppColors.primaryText,
        letterSpacing: -0.5,
      );

  static TextStyle sectionTitle({double size = 18}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.primaryText,
        letterSpacing: -0.2,
      );

  static TextStyle cardTitle({double size = 14}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.primaryText,
      );

  static TextStyle body({double size = 13, Color? color}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color ?? AppColors.primaryText,
      );

  static TextStyle caption({double size = 11, Color? color}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.secondaryText,
      );

  static TextStyle pill({double size = 10.5, Color? color}) => GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.primaryText,
        letterSpacing: 0.4,
      );

  static TextTheme get textTheme => GoogleFonts.dmSansTextTheme().apply(
        bodyColor: AppColors.primaryText,
        displayColor: AppColors.primaryText,
      );
}
