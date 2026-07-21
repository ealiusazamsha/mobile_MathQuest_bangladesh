// MathQuest smoke test (replaces Flutter's generated counter template).
//
// Timeout root cause fixed 2026-07-19: the previous version used
// pumpAndSettle, which never settles while the splash screen's
// CircularProgressIndicator animates, and databaseFactoryFfi, whose
// worker-isolate completions stall behind the widget-test fake clock.
// This version uses the no-isolate sqlite factory and bounded pump()
// durations only, and completes in seconds.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/app/app.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // No-isolate factory: sqlite futures complete on the test event loop
  // instead of a worker isolate the fake clock cannot drive.
  databaseFactory = databaseFactoryFfiNoIsolate;

  testWidgets('app builds, shows splash, and reaches onboarding',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = await AppDatabase.open(overridePath: inMemoryDatabasePath);
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MathQuestApp(),
    ));

    // Splash frame: spinner visible, no exceptions.
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Deterministic bounded pumps (max 5 simulated seconds) until the
    // fresh-install boot navigates to onboarding language selection.
    var reachedOnboarding = false;
    for (var i = 0; i < 50 && !reachedOnboarding; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      reachedOnboarding = find.text('বাংলা').evaluate().isNotEmpty;
    }
    expect(tester.takeException(), isNull);
    expect(reachedOnboarding, isTrue,
        reason: 'fresh install must land on language selection');

    // Dispose the widget tree (and providers) before teardown closes the db.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
