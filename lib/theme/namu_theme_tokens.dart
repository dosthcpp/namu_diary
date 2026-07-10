import 'package:flutter/material.dart';
import 'package:namu_diary/constants.dart';

class NamuColorTokens {
  final Color primary;
  final Color onPrimary;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color onSurface;
  final Color onSurfaceVariant;

  const NamuColorTokens({
    required this.primary,
    required this.onPrimary,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.onSurface,
    required this.onSurfaceVariant,
  });
}

class NamuTextTokens {
  final TextStyle body;
  final TextStyle meta;

  const NamuTextTokens({
    required this.body,
    required this.meta,
  });
}

const namuLightColorTokens = NamuColorTokens(
  primary: Color(kMainColor),
  onPrimary: Colors.white,
  surface: Color(0xfffefefe),
  surfaceContainerLowest: Colors.white,
  onSurface: Colors.black87,
  onSurfaceVariant: Colors.black54,
);

const namuDarkColorTokens = NamuColorTokens(
  primary: Color(kMainColor),
  onPrimary: Color(0xff0b1f12),
  surface: Color(0xff1a1c17),
  surfaceContainerLowest: Color(0xff131410),
  onSurface: Color(0xfff0f1ea),
  onSurfaceVariant: Color(0xffc4c8bd),
);

ThemeData buildNamuTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? namuDarkColorTokens
      : namuLightColorTokens;
  final baseTheme = ThemeData(brightness: brightness);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: colors.primary,
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    surface: colors.surface,
    onSurface: colors.onSurface,
    surfaceContainerLowest: colors.surfaceContainerLowest,
    onSurfaceVariant: colors.onSurfaceVariant,
  );

  return baseTheme.copyWith(
    primaryColor: colors.primary,
    scaffoldBackgroundColor: colors.surface,
    canvasColor: colors.surface,
    cardColor: colors.surfaceContainerLowest,
    colorScheme: colorScheme,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      elevation: 0,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLowest,
    ),
    textTheme: baseTheme.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    ),
  );
}

extension NamuThemeTokens on BuildContext {
  NamuColorTokens get namuScheme {
    final mediaBrightness = MediaQuery.maybeOf(this)?.platformBrightness;
    final themeBrightness = Theme.of(this).brightness;
    final isDark = mediaBrightness == Brightness.dark ||
        themeBrightness == Brightness.dark;

    return isDark ? namuDarkColorTokens : namuLightColorTokens;
  }

  NamuTextTokens get namuText {
    final colors = namuScheme;

    return NamuTextTokens(
      body: TextStyle(color: colors.onSurface),
      meta: TextStyle(color: colors.onSurfaceVariant),
    );
  }
}
