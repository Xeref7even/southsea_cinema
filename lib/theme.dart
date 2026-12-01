import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';

ThemeData buildDarkTheme() {
  const ColorScheme colors = ColorScheme.dark(
    primary: cinemaBrand,
    onPrimary: cinemaBackground,
    surface: cinemaSurface,
    onSurface: cinemaFontWhite,
    onSurfaceVariant: cinemaFontMuted,
  );
  return _buildTheme(colors, cinemaBackground);
}

ThemeData buildLightTheme() {
  const ColorScheme colors = ColorScheme.light(
    primary: cinemaBrand,
    onPrimary: cinemaBackground,
    surface: cinemaLightSurface,
    onSurface: cinemaFontDark,
    onSurfaceVariant: cinemaFontMutedLight,
  );
  return _buildTheme(colors, cinemaLightBackground);
}

ThemeData _buildTheme(ColorScheme colors, Color background) {
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      iconTheme: const IconThemeData(color: cinemaBrand),
      titleTextStyle: cinemaHeaderStyle.copyWith(color: colors.onSurface),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
