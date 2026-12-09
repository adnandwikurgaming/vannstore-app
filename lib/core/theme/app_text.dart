import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Text style dari Figma: Fraunces untuk judul, Plus Jakarta Sans untuk teks UI.
class AppText {
  AppText._();

  static TextStyle display = GoogleFonts.fraunces(
      fontSize: 28, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.15);
  static TextStyle title = GoogleFonts.fraunces(
      fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.ink);
  static TextStyle heading = GoogleFonts.plusJakartaSans(
      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink);
  static TextStyle body = GoogleFonts.plusJakartaSans(
      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.ink, height: 1.4);
  static TextStyle bodyMuted = GoogleFonts.plusJakartaSans(
      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.ink2, height: 1.4);
  static TextStyle caption = GoogleFonts.plusJakartaSans(
      fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.ink2);
  static TextStyle label = GoogleFonts.plusJakartaSans(
      fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.2);
  static TextStyle price = GoogleFonts.plusJakartaSans(
      fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.roseDeep);
}
