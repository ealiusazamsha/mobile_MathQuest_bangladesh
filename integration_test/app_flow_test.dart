import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mathquest_bangladesh/app/app.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// First-launch flow on a real device/emulator (verification step 4):
/// splash -> onboarding (language, story, profile) -> home.
///
/// Run with: flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch reaches home through onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = await AppDatabase.open();

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MathQuestApp(),
    ));
    // Bounded pumps instead of pumpAndSettle: the splash spinner animates
    // forever, so pumpAndSettle would spin until its 10-minute timeout.
    var booted = false;
    for (var i = 0; i < 100 && !booted; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      booted = find.text('বাংলা').evaluate().isNotEmpty ||
          find.byIcon(Icons.play_arrow).evaluate().isNotEmpty;
    }
    expect(booted, isTrue, reason: 'splash must navigate within 10s');

    // Fresh install -> onboarding language step (unless a previous test run
    // left profiles; then home appears directly, which is also valid).
    final bangla = find.text('বাংলা');
    if (bangla.evaluate().isNotEmpty) {
      await tester.tap(bangla);
      await tester.pumpAndSettle();
      // Story step -> next.
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();
      // Profile step.
      await tester.enterText(find.byType(TextField).first, 'পরীক্ষা');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ElevatedButton).first);
      // Profile creation writes to the database, then navigates home.
      var home = false;
      for (var i = 0; i < 100 && !home; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        home = find.byIcon(Icons.play_arrow).evaluate().isNotEmpty;
      }
      expect(home, isTrue, reason: 'profile creation must reach home');
    }

    // Home shows the continue (play) button.
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    await db.close();
  });
}
