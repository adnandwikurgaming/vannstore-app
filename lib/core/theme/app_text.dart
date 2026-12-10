import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografi Vann Store: Playfair Display untuk judul, Inter untuk teks UI.
///
/// Skala ukuran memakai golden ratio (φ = 1,618). Satu langkah φ (14 → 22,6)
/// terlalu jauh untuk layar HP, jadi dipakai setengah langkah, yaitu √φ ≈ 1,272:
///
///   11 ← 14 → 18 → 23 → 29 → 37
///   caption · body · heading · title · display · hero
///
/// Tiap dua langkah tepat satu φ (14 × 1,618 ≈ 23, 18 × 1,618 ≈ 29).
/// Tinggi baris teks paragraf juga φ (1,6).
class AppText {
  AppText._();

  // --- Skala ukuran (pakai ini, jangan angka lepas) ---
  static const double sizeCaption = 11;
  static const double sizeBody = 14;
  static const double sizeHeading = 18;
  static const double sizeTitle = 23;
  static const double sizeDisplay = 29;
  static const double sizeHero = 37;

  /// Tinggi baris paragraf = golden ratio.
  static const double lineHeightBody = 1.6;

  // --- Playfair Display: judul ---
  static TextStyle hero = GoogleFonts.playfairDisplay(
      fontSize: sizeHero, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.15);
  static TextStyle display = GoogleFonts.playfairDisplay(
      fontSize: sizeDisplay, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.2);
  static TextStyle title = GoogleFonts.playfairDisplay(
      fontSize: sizeTitle, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.25);

  // --- Inter: teks UI ---
  static TextStyle heading = GoogleFonts.inter(
      fontSize: sizeHeading, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.3);
  static TextStyle body = GoogleFonts.inter(
      fontSize: sizeBody, fontWeight: FontWeight.w400, color: AppColors.ink,
      height: lineHeightBody);
  static TextStyle bodyMuted = GoogleFonts.inter(
      fontSize: sizeBody, fontWeight: FontWeight.w400, color: AppColors.ink2,
      height: lineHeightBody);
  static TextStyle caption = GoogleFonts.inter(
      fontSize: sizeCaption, fontWeight: FontWeight.w500, color: AppColors.ink2, height: 1.4);
  static TextStyle label = GoogleFonts.inter(
      fontSize: sizeCaption, fontWeight: FontWeight.w600, letterSpacing: 0.4);
  static TextStyle price = GoogleFonts.inter(
      fontSize: sizeHeading, fontWeight: FontWeight.w700, color: AppColors.roseDeep);
  static TextStyle button = GoogleFonts.inter(
      fontSize: sizeBody, fontWeight: FontWeight.w600);

  /// TextTheme Material dengan skala yang sama, supaya widget bawaan
  /// (AppBar, TextField, ListTile, dialog, chip) ikut selaras.
  static TextTheme textTheme(TextTheme base) {
    final inter = GoogleFonts.interTextTheme(base);
    TextStyle serif(TextStyle? s, double size, FontWeight w) =>
        GoogleFonts.playfairDisplay(textStyle: s, fontSize: size, fontWeight: w);
    TextStyle sans(TextStyle? s, double size, FontWeight w, [double? h]) =>
        s!.copyWith(fontSize: size, fontWeight: w, height: h);
    return inter.copyWith(
      displayLarge: serif(inter.displayLarge, sizeHero, FontWeight.w700),
      displayMedium: serif(inter.displayMedium, sizeDisplay, FontWeight.w700),
      displaySmall: serif(inter.displaySmall, sizeTitle, FontWeight.w600),
      headlineLarge: serif(inter.headlineLarge, sizeDisplay, FontWeight.w700),
      headlineMedium: serif(inter.headlineMedium, sizeTitle, FontWeight.w600),
      headlineSmall: serif(inter.headlineSmall, sizeTitle, FontWeight.w600),
      titleLarge: serif(inter.titleLarge, sizeTitle, FontWeight.w600),
      titleMedium: sans(inter.titleMedium, sizeHeading, FontWeight.w600),
      titleSmall: sans(inter.titleSmall, sizeBody, FontWeight.w600),
      bodyLarge: sans(inter.bodyLarge, sizeBody, FontWeight.w400, lineHeightBody),
      bodyMedium: sans(inter.bodyMedium, sizeBody, FontWeight.w400, lineHeightBody),
      bodySmall: sans(inter.bodySmall, sizeCaption, FontWeight.w500),
      labelLarge: sans(inter.labelLarge, sizeBody, FontWeight.w600),
      labelMedium: sans(inter.labelMedium, sizeCaption, FontWeight.w600),
      labelSmall: sans(inter.labelSmall, sizeCaption, FontWeight.w500),
    );
  }
}
