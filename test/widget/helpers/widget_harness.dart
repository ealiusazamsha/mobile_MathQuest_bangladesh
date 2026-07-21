import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/app/localization/app_localizations.dart';

/// Deterministic widget-test harness.
///
/// Root cause of the 2026-07-19 nine-test failure wave: the production
/// AppLocalizations delegate and rootBundle-based curriculum loading resolve
/// on the REAL event loop (platform-channel asset IO), while bounded
/// fake-async pump loops advance almost no real time — so whether the first
/// frame ever rendered content was a timing race (first test in each file
/// happened to win it; the rest lost). This harness removes the race:
/// localization is injected synchronously from File IO and tests pump until
/// a target appears, surfacing exceptions and a tree summary on timeout.
class TestL10nDelegate extends LocalizationsDelegate<AppLocalizations> {
  const TestL10nDelegate(this.loc);

  final AppLocalizations loc;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(loc);

  @override
  bool shouldReload(TestL10nDelegate old) => false;
}

/// Loads real translation content synchronously (no platform channels).
AppLocalizations loadTestL10n([String code = 'en']) {
  final raw = File('assets/i18n/$code.json').readAsStringSync();
  final map = (jsonDecode(raw) as Map<String, dynamic>)
      .map((k, v) => MapEntry(k, v.toString()));
  return AppLocalizations(Locale(code), map);
}

/// Wraps [child] in a MaterialApp whose localization resolves synchronously.
Widget harnessApp(Widget child, {AppLocalizations? l10n}) {
  final loc = l10n ?? loadTestL10n();
  return MaterialApp(
    locale: loc.locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      TestL10nDelegate(loc),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

/// Pumps in short deterministic steps until [finder] matches, failing with
/// diagnostics (pending exception + tree summary) instead of hanging.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 60,
  Duration step = const Duration(milliseconds: 100),
}) async {
  for (var i = 0; i < maxPumps; i++) {
    final exception = tester.takeException();
    if (exception != null) {
      fail('Exception while waiting for $finder: $exception');
    }
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(step);
  }
  final roots = tester.allWidgets.take(40).map((w) => w.runtimeType).toSet();
  fail('Timed out waiting for $finder after $maxPumps pumps.\n'
      'Widget types present: $roots');
}
