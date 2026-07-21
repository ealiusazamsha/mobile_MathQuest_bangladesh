import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('achievements route opens from home with real progress',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('ach', 'Asha', coins: 120, xp: 50);
    await env.selectProfile('ach');
    await seedThrough(env, 'ach', 1);
    await env.pumpApp(tester);
    await waitFor(tester, find.byKey(const Key('home-achievements')));
    await tester.ensureVisible(find.byKey(const Key('home-achievements')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('home-achievements')));
    await waitFor(tester, find.byKey(const Key('achievements-list')));
    expect(find.byKey(const Key('achievement-first_lesson')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('achievement-chapter_01_clear')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
        find.byKey(const Key('achievement-chapter_01_clear')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('achievement-crystal_restored')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
        find.byKey(const Key('achievement-crystal_restored')), findsOneWidget);
    await env.dispose(tester);
  });
}
