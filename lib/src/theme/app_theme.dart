import 'package:flutter/material.dart';
import '../state/app_state.dart';

ColorSeed _seedForVariant(ThemeVariant v) {
  switch (v) {
    case ThemeVariant.playful:
      return const ColorSeed(Color(0xFF06B6D4), Color(0xFFF59E0B));
    case ThemeVariant.corporate:
      return const ColorSeed(Color(0xFF1F4B99), Color(0xFF10B981));
    case ThemeVariant.futuristic:
      return const ColorSeed(Color(0xFF8B5CF6), Color(0xFF22D3EE));
    case ThemeVariant.modern:
    default:
      return const ColorSeed(Color(0xFF4F46E5), Color(0xFF06B6D4));
  }
}

class ColorSeed {
  final Color primary;
  final Color accent;
  const ColorSeed(this.primary, this.accent);
}

ThemeData buildTheme(AppState state, Brightness brightness) {
  final seed = _seedForVariant(state.themeVariant);
  final scheme = ColorScheme.fromSeed(
    seedColor: seed.primary,
    brightness: brightness,
  );

  // Accessibility tweaks
  // NOTE: Jangan gunakan TextTheme.apply(fontSizeFactor/fontSizeDelta) di Flutter versi baru.
  // Itu akan memicu assertion ketika text styles sudah punya fontSize.
  // Text scaling ditangani via MediaQuery.textScaler di lib/src/app.dart.
  final baseRadius = 18.0;

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: scheme.outlineVariant),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.standard,
    textTheme: ThemeData(brightness: brightness).textTheme.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface.withOpacity(0.9),
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    // Flutter versi baru memakai CardThemeData (bukan CardTheme).
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerHighest.withOpacity(brightness == Brightness.dark ? 0.35 : 0.70),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(baseRadius)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(borderSide: BorderSide(color: scheme.primary, width: 1.5)),
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withOpacity(brightness == Brightness.dark ? 0.25 : 0.60),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: TextStyle(color: scheme.onSurface),
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surfaceContainerHighest.withOpacity(brightness == Brightness.dark ? 0.20 : 0.50),
      selectedColor: scheme.primaryContainer,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant.withOpacity(0.7)),
  );
}
