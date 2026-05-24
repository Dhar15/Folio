import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Palette ─────────────────────────────────────────────────────────────────
const Color kBg           = Color(0xFFFDFAF5);
const Color kSurface      = Color(0xFFFFFFFF);
const Color kInk          = Color(0xFF1A1410);
const Color kInkMuted     = Color(0xFF6B6159);
const Color kPrimary      = Color(0xFF2C5F2E);
const Color kPrimaryLight = Color(0xFFEBF3EB);
const Color kPrimaryDark  = Color(0xFF1A3D1C);
const Color kAccent       = Color(0xFFC9922A);
const Color kAccentLight  = Color(0xFFFDF3E3);
const Color kBorder       = Color(0xFFE8E0D5);
const Color kBorderLight  = Color(0xFFF0EBE3);
const Color kDanger       = Color(0xFFB03A2E);
const Color kDangerLight  = Color(0xFFFDEDEC);

// ── Text styles ──────────────────────────────────────────────────────────────
TextStyle serifStyle({
  double size = 16,
  FontWeight weight = FontWeight.w400,
  Color color = kInk,
  double? height,
}) =>
    GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

TextStyle sansStyle({
  double size = 14,
  FontWeight weight = FontWeight.w400,
  Color color = kInk,
  double? height,
}) =>
    GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

// ── Card decoration ──────────────────────────────────────────────────────────
BoxDecoration cardDecoration({bool elevated = false}) => BoxDecoration(
      color: kSurface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: kBorder, width: 1),
      boxShadow: elevated
          ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]
          : [],
    );

// ── Material theme ───────────────────────────────────────────────────────────
ThemeData folioTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: kBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kPrimary,
        brightness: Brightness.light,
        surface: kSurface,
      ).copyWith(
        primary: kPrimary,
        secondary: kAccent,
        surface: kSurface,
      ),
      textTheme: GoogleFonts.dmSansTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: kSurface,
        foregroundColor: kInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: serifStyle(size: 22, weight: FontWeight.w700),
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: kSurface,
        indicatorColor: kPrimaryLight,
        iconTheme: WidgetStateProperty.all(
          const IconThemeData(
            color: kInkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.all(sansStyle(size: 12)),
        surfaceTintColor: Colors.transparent,
      ),
      dividerColor: kBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
