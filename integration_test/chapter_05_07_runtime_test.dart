import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chapter 5 locked until chapters 1–4 complete', (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('r57', 'Rafi');
    await env.selectProfile('r57');
    await seedThrough(env, 'r57', 3);
    await env.pumpApp(tester);
    await expectChapterLockedOnMap(tester, 5);
    await env.dispose(tester);
  });

  for (final ch in [5, 6, 7]) {
    testWidgets('chapter $ch opens every lesson to an activity',
        (tester) async {
      final env = await TestEnv.fresh();
      await env.seedProfile('r57', 'Rafi');
      await env.selectProfile('r57');
      await seedThrough(env, 'r57', ch - 1);
      // Intra-chapter sequence requires prior lessons complete to unlock.
      await env.seedChapterComplete('r57', ch, lessons: lessonCountFor(ch));
      await env.pumpApp(tester);
      await openChapterRegion(tester, ch);
      await openEveryLessonToActivity(
        tester,
        expectedLessons: lessonCountFor(ch),
        chapter: ch,
      );
      await env.dispose(tester);
    });
  }
}
