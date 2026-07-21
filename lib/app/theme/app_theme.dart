import 'package:flutter/material.dart';

import '../../core/theme/game_tokens.dart';

/// Child-friendly adventure theme with large touch targets (SRS 22).
class AppTheme {
  AppTheme._();

  static const seedColor = GameTokens.ocean;

  static ThemeData light({bool highContrast = false, bool largerText = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      contrastLevel: highContrast ? 1.0 : 0.0,
      brightness: Brightness.light,
    ).copyWith(
      primary: GameTokens.ocean,
      secondary: GameTokens.sun,
      tertiary: GameTokens.coral,
      surface: GameTokens.mist,
    );
    final textScale = largerText ? 1.2 : 1.0;
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: VisualDensity.comfortable,
      scaffoldBackgroundColor: GameTokens.mist,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontSizeFactor: textScale,
        bodyColor: GameTokens.ink,
        displayColor: GameTokens.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: GameTokens.cloud.withValues(alpha: 0.92),
        foregroundColor: GameTokens.ink,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20 * textScale,
          fontWeight: FontWeight.w800,
          color: GameTokens.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: GameTokens.cloud,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GameTokens.radiusMd),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, GameTokens.touchMin),
          backgroundColor: GameTokens.ocean,
          foregroundColor: GameTokens.cloud,
          textStyle: TextStyle(
            fontSize: 18 * textScale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, GameTokens.touchMin),
          foregroundColor: GameTokens.ink,
          side: const BorderSide(color: GameTokens.ocean, width: 2),
          textStyle: TextStyle(
            fontSize: 17 * textScale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GameTokens.radiusMd),
          ),
        ),
      ),
    );
  }
}
