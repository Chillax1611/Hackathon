import 'package:flutter/material.dart';

/// Paleta del prototipo web original de VIONTRIA.
abstract final class VColors {
  static const canvas = Color(0xFFF7FAF9);
  static const ink = Color(0xFF18383E);
  static const muted = Color(0xFF809399);
  static const brand = Color(0xFF18AE91);
  static const brandDark = Color(0xFF168975);
  static const sidebar = Color(0xFF10363C);
  static const sidebarText = Color(0xFFB8D0D0);
  static const stroke = Color(0xFFE7EFED);
  static const mint = Color(0xFFE6F8F1);
  static const peach = Color(0xFFFFF1DF);
  static const lavender = Color(0xFFF0EDFF);
  static const pale = Color(0xFFE7F5EF);
}

ThemeData buildViontriaTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: VColors.brand).copyWith(
    primary: VColors.brand,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: VColors.ink,
    outline: VColors.stroke,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: VColors.canvas,
    fontFamily: 'Arial',
    splashColor: VColors.mint,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: VColors.ink,
        fontSize: 31,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -.7,
      ),
      titleLarge: TextStyle(
        color: VColors.ink,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: TextStyle(
        color: VColors.ink,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
      bodyMedium: TextStyle(
        color: VColors.muted,
        fontSize: 13,
        height: 1.5,
      ),
      bodySmall: TextStyle(color: VColors.muted, fontSize: 11),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFFAFDFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VColors.stroke),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: VColors.stroke),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
    ),
  );
}
