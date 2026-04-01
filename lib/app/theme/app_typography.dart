import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class NexusTypography {
  static String get _fontFamily => 'Inter';

  // ── Display ────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.15,
      );

  static TextStyle get displayMedium => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.2,
      );

  static TextStyle get displaySmall => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.25,
      );

  // ── Headline ───────────────────────────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.3,
      );

  static TextStyle get headlineMedium => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
      );

  static TextStyle get headlineSmall => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
      );

  // ── Title ──────────────────────────────────────────────────
  static TextStyle get titleLarge => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.35,
      );

  static TextStyle get titleMedium => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.4,
      );

  static TextStyle get titleSmall => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.4,
      );

  // ── Body ───────────────────────────────────────────────────
  static TextStyle get bodyLarge => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.5,
      );

  static TextStyle get bodyMedium => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.2,
        height: 1.45,
      );

  static TextStyle get bodySmall => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        height: 1.4,
      );

  // ── Label ──────────────────────────────────────────────────
  static TextStyle get labelLarge => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        height: 1.4,
      );

  static TextStyle get labelMedium => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        height: 1.35,
      );

  static TextStyle get labelSmall => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.35,
      );

  // ── Chat-specific ──────────────────────────────────────────
  static TextStyle get messageBody => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        height: 1.45,
      );

  static TextStyle get messageSender => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
      );

  static TextStyle get messageTimestamp => GoogleFonts.getFont(
        _fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.2,
      );

  static TextTheme textTheme(Color textColor) => TextTheme(
        displayLarge: displayLarge.copyWith(color: textColor),
        displayMedium: displayMedium.copyWith(color: textColor),
        displaySmall: displaySmall.copyWith(color: textColor),
        headlineLarge: headlineLarge.copyWith(color: textColor),
        headlineMedium: headlineMedium.copyWith(color: textColor),
        headlineSmall: headlineSmall.copyWith(color: textColor),
        titleLarge: titleLarge.copyWith(color: textColor),
        titleMedium: titleMedium.copyWith(color: textColor),
        titleSmall: titleSmall.copyWith(color: textColor),
        bodyLarge: bodyLarge.copyWith(color: textColor),
        bodyMedium: bodyMedium.copyWith(color: textColor),
        bodySmall: bodySmall.copyWith(color: textColor),
        labelLarge: labelLarge.copyWith(color: textColor),
        labelMedium: labelMedium.copyWith(color: textColor),
        labelSmall: labelSmall.copyWith(color: textColor),
      );
}
