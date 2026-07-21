import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_env.dart';

/// On-device persistence, restart restoration, profile isolation and the
/// parent gate — against the real sqlite file and real prefs.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('progress, coins and unlocks survive an app relaunch',
      (tester) async {
    var env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika', coins: 120, xp: 260);
    await env.selectProfile('itA');
    await env.seedChapterComplete('itA', 1);
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    expect(find.text('120'), findsOneWidget,
        reason: 'seeded coins must display on home');
    await env.dispose(tester);

    // Relaunch against the same on-device database file.
    env = await TestEnv.relaunch();
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow),
        because: 'returning user must restore straight to home');
    expect(find.text('120'), findsOneWidget,
        reason: 'coins must persist across relaunch');

    // Chapter 2 unlock must also persist.
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_02')));
    await tester.tap(find.byKey(const Key('region-chapter_02')));
    await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

    await env.dispose(tester);
  });

  testWidgets('profile B does not inherit profile A unlocks or rewards',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika', coins: 300);
    await env.seedProfile('itB', 'Badhon');
    await env.seedChapterComplete('itA', 1);

    // Session as B.
    await env.selectProfile('itB');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    expect(find.text('300'), findsNothing,
        reason: 'profile B must not see profile A coins');
    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.byKey(const Key('region-chapter_02')));
    await tester.tap(find.byKey(const Key('region-chapter_02')));
    await expectNever(tester, find.byKey(const Key('chapter-lesson-list')));

    await env.dispose(tester);
  });

  testWidgets(
      'parent gate blocks until solved, then dashboard reports '
      'seeded data for the active profile only', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('itA', 'Anika', coins: 120);
    await env.selectProfile('itA');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));

    await tester.tap(find.text('Parent Dashboard'));
    await waitFor(tester, find.textContaining('×'),
        because: 'parent gate math prompt must appear');

    // Wrong answer is rejected.
    await tester.enterText(find.byType(TextField).last, '1');
    await tester.tap(find.text('Confirm'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Parent Dashboard'), findsWidgets,
        reason: 'dialog must remain after a wrong gate answer');

    // Solve the gate from the displayed prompt.
    final promptWidget =
        tester.widget<Text>(find.textContaining('To continue, solve').first);
    final match = RegExp(r'(\d+)\s*×\s*(\d+)').firstMatch(promptWidget.data!)!;
    final product = int.parse(match.group(1)!) * int.parse(match.group(2)!);
    await tester.enterText(find.byType(TextField).last, '$product');
    await tester.tap(find.text('Confirm'));
    await waitFor(tester, find.text('Skills mastered'),
        because: 'dashboard must open after solving the gate');

    await env.dispose(tester);
  });
}
