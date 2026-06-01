import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Core palette ──────────────────────────────────────────────────────────

const kBg        = Color(0xFF111318); // page background
const kSurface   = Color(0xFF0D0F13); // cards, headers, nav
const kSurface2  = Color(0xFF161820); // dividers, tracks
const kSurface3  = Color(0xFF1E2028); // elevated surfaces
const kBorder    = Color(0xFF1E2028); // default border
const kBorder2   = Color(0xFF2A2D35); // stronger border

const kAmber     = Color(0xFFE8A020); // primary action / progress
const kAmberDim  = Color(0xFF3A2A08); // amber background tint

const kTextPrimary   = Color(0xFFD4D8E2);
const kTextSecondary = Color(0xFF8A8F9E);
const kTextMuted     = Color(0xFF4A5060);
const kTextDim       = Color(0xFF2E3340);

// Category tag colors — desaturated, dark-mode adapted
const kCatWork     = Color(0xFFC07820); // amber-earth
const kCatWorkBg   = Color(0xFF1A1409);
const kCatPersonal = Color(0xFF8AB040); // olive-green
const kCatPersonalBg = Color(0xFF1A1E0F);
const kCatHealth   = Color(0xFF4A88B8); // steel-blue
const kCatHealthBg = Color(0xFF0F141A);

// Priority bar colors
const kPriorityHigh   = Color(0xFFA03030);
const kPriorityMed    = Color(0xFFE8A020);
const kPriorityLow    = Color(0xFF3A5A3A);
const kPriorityNone   = Color(0xFF1E2028);

// Status colors
const kDanger     = Color(0xFFB04040);
const kDangerBg   = Color(0xFF1A0F0F);
const kSuccess    = Color(0xFF5A8A3A);
const kSuccessBg  = Color(0xFF111A0F);
const kWarn       = Color(0xFFC07820);
const kWarnBg     = Color(0xFF1A1409);

// ── Theme ─────────────────────────────────────────────────────────────────

ThemeData darkTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.dark(
        primary: kAmber,
        onPrimary: kSurface,
        surface: kSurface,
        onSurface: kTextPrimary,
        surfaceContainerHighest: kSurface3,
        outline: kBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: kSurface,
        foregroundColor: kTextPrimary,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: kTextPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
        iconTheme: IconThemeData(color: kTextSecondary),
        actionsIconTheme: IconThemeData(color: kTextSecondary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: kAmber,
        unselectedItemColor: kTextMuted,
        backgroundColor: kSurface,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kAmber,
        foregroundColor: kSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: kSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: kBorder, width: 0.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: kSurface2,
        thickness: 0.5,
        space: 0,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: kTextMuted,
        textColor: kTextPrimary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? kSurface : kTextMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? kAmber : kSurface3;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kSurface3,
        hintStyle: const TextStyle(color: kTextMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: kAmber, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: kAmber),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kAmber,
          foregroundColor: kSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: kSurface3,
        contentTextStyle: TextStyle(color: kTextPrimary),
        behavior: SnackBarBehavior.floating,
      ),
    );

ThemeData lightTheme() => darkTheme(); // force dark only per design spec

// ── Helpers ───────────────────────────────────────────────────────────────

Color hexColor(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

Color hexColorBg(String hex) {
  final c = hexColor(hex);
  return Color.fromARGB(28, c.red, c.green, c.blue);
}

Color rateColor(double rate) {
  if (rate >= 0.8) return kSuccess;
  if (rate >= 0.5) return kWarn;
  return kDanger;
}

Color rateBgColor(double rate) {
  if (rate >= 0.8) return kSuccessBg;
  if (rate >= 0.5) return kWarnBg;
  return kDangerBg;
}

String weekdayName(int wd) {
  const n = ['', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  return n[wd];
}

String weekdayFullName(int wd) {
  const n = ['', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];
  return n[wd];
}

String monthName(int m) {
  const n = ['', 'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  return n[m];
}

String monthFullName(int m) {
  const n = [
    '', 'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];
  return n[m];
}

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String formatDateShort(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

// Preset colors for category picker
const kPresetColors = [
  'C07820', '8AB040', '4A88B8', 'B04040',
  '5A8A3A', '6A5A9A', '3A8A8A', 'A05A30',
  '7A6A20', '4A6A9A', '8A4A6A', '5A7A4A',
];

// Preset icons for category picker
const kPresetIcons = [
  '💼', '🙂', '🏃', '📚', '🎨', '🏠', '💰', '✈️',
  '🎵', '🍎', '🐾', '⭐', '🔧', '💡', '🎯', '📌',
];
