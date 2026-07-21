import 'package:flutter/material.dart';

/// Central design tokens for the MathQuest adventure UI.
/// Prefer these over ad-hoc colors/durations in feature widgets.
abstract final class GameTokens {
  // Brand / adventure palette (balanced, child-friendly — not purple-default).
  static const Color ocean = Color(0xFF0D9488);
  static const Color sun = Color(0xFFF59E0B);
  static const Color sky = Color(0xFF38BDF8);
  static const Color leaf = Color(0xFF22C55E);
  static const Color coral = Color(0xFFF97316);
  static const Color ink = Color(0xFF1E293B);
  static const Color mist = Color(0xFFF0F9FF);
  static const Color cloud = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF16A34A);
  static const Color retry = Color(0xFFEA580C);
  static const Color locked = Color(0xFF94A3B8);

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  static const double radiusSm = 12;
  static const double radiusMd = 20;
  static const double radiusLg = 28;
  static const double radiusPill = 999;

  static const double touchMin = 48;
  static const double iconMd = 28;
  static const double iconLg = 40;

  static const Duration tap = Duration(milliseconds: 120);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration question = Duration(milliseconds: 280);
  static const Duration reward = Duration(milliseconds: 800);
  static const Duration celebrate = Duration(milliseconds: 1400);

  static const Curve bounceOut = Curves.easeOutBack;
  static const Curve softIn = Curves.easeInOutCubic;

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: ink.withValues(alpha: 0.08),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static LinearGradient skyGradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE0F2FE), mist, Color(0xFFCCFBF1)],
  );
}
