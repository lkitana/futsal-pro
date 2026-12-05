import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna persis dari futsalpro_kasir_design_system.md
class AppColors {
  const AppColors._();

  static const brandOrange = Color(0xFFFF5A1F);
  static const primary = Color(0xFFAE3200);
  static const onPrimary = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFCF9F8);
  static const onSurface = Color(0xFF181818);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF6F3F2);
  static const surfaceContainer = Color(0xFFF0EDED);
  static const outline = Color(0xFFE5E2E1);
  static const onSurfaceVariant = Color(0xFF5B4038);
  static const textMuted = Color(0xFF71717A);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFFBA1A1A);

  // Status colors
  static const statusPendingBg = Color(0xFFFEF3C7);
  static const statusPendingText = Color(0xFF92400E);
  static const statusConfirmedBg = Color(0xFFDCFCE7);
  static const statusConfirmedText = Color(0xFF166534);
  static const statusCompletedBg = Color(0xFFDBEAFE);
  static const statusCompletedText = Color(0xFF1E40AF);
  static const statusCancelledBg = Color(0xFFFFDAD6);
  static const statusCancelledText = Color(0xFFBA1A1A);
  static const maintenanceBg = Color(0xFFE5E2E1);
  static const maintenanceText = Color(0xFF5B4038);
  static const snackbarBg = Color(0xFF181818);
  static const snackbarText = Color(0xFFFFFFFF);
}

/// Gaya teks persis dari design system: Archivo Narrow, IBM Plex Sans, IBM Plex Mono.
class AppText {
  const AppText._();

  static TextStyle _archivo(double size, double line, FontWeight w) => GoogleFonts.archivoNarrow(
        fontSize: size,
        height: line / size,
        fontWeight: w,
        color: AppColors.onSurface,
      );

  static TextStyle _plex(double size, double line, FontWeight w, {double letterSpacing = 0.0}) => GoogleFonts.ibmPlexSans(
        fontSize: size,
        height: line / size,
        fontWeight: w,
        letterSpacing: letterSpacing,
        color: AppColors.onSurface,
      );

  static TextStyle _mono(double size, double line, FontWeight w) => GoogleFonts.ibmPlexMono(
        fontSize: size,
        height: line / size,
        fontWeight: w,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineLg => _archivo(24, 30, FontWeight.w700);
  static TextStyle get headlineMd => _archivo(18, 24, FontWeight.w700);
  static TextStyle get titleMd => _plex(15, 20, FontWeight.w600);
  static TextStyle get bodyMd => _plex(13, 18, FontWeight.w400);
  static TextStyle get labelSm => _plex(11, 14, FontWeight.w600, letterSpacing: 0.5);
  static TextStyle get monoLg => _mono(16, 22, FontWeight.w500);
  static TextStyle get monoMd => _mono(13, 18, FontWeight.w500);
  static TextStyle get monoSm => _mono(11, 14, FontWeight.w500);
}

extension TextStyleX on TextStyle {
  TextStyle warna(Color c) => copyWith(color: c);
  TextStyle get tebal => copyWith(fontWeight: FontWeight.w700);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.ibmPlexSansTextTheme(base.textTheme),
  );
}
