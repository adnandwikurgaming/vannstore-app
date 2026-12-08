import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';

/// Typography scale aligned with the VannStore Figma text styles.
abstract final class VannTypography {
  static TextStyle displayLarge({Color color = VannColors.ink}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 23,
        fontWeight: FontWeight.w600,
        height: 28 / 23,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle displayItalic({Color color = VannColors.rose}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.italic,
        height: 32 / 26,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle storeTitle({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle statNumber({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle titleMedium({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 22 / 17,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle titleSmall({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 20 / 15,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle priceMedium({Color color = VannColors.roseDeep}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 20 / 15,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyLarge({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 22 / 15,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyMediumStrong({Color color = VannColors.ink}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodyMedium({Color color = VannColors.ink2}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle bodySmall({Color color = VannColors.ink2}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle labelSmall({Color color = VannColors.ink2}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle labelExtraSmall({Color color = VannColors.muted}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0,
        color: color,
      );
}

