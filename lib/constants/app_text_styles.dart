import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display / headings (Playfair Display) ──────────────────────────────
  static TextStyle get heroNumber => GoogleFonts.playfairDisplay(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        height: 1,
      );

  static TextStyle get screenTitle => GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );

  static TextStyle get sectionTitle => GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );

  static TextStyle get cardTitle => GoogleFonts.playfairDisplay(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: 1.3,
      );

  static TextStyle get detailTitle => GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: 1.25,
      );

  static TextStyle get quoteText => GoogleFonts.playfairDisplay(
        fontSize: 13,
        fontStyle: FontStyle.italic,
        color: AppColors.ink,
        height: 1.7,
      );

  // ── Body (DM Sans) ─────────────────────────────────────────────────────
  static TextStyle get body => GoogleFonts.dmSans(
        fontSize: 14,
        color: AppColors.ink,
        height: 1.6,
      );

  static TextStyle get bodyMuted => GoogleFonts.dmSans(
        fontSize: 13,
        color: AppColors.inkMuted,
      );

  static TextStyle get label => GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      );

  static TextStyle get caption => GoogleFonts.dmSans(
        fontSize: 11,
        color: AppColors.inkMuted,
      );

  static TextStyle get buttonText => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      );
}
