import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

/// Opens each chapter guardian lesson through intro to a live activity.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (var ch = 1; ch <= 14; ch++) {
    final chapter = ch;
    testWidgets('chapter $chapter guardian activity renders', (tester) async {
      final env = await TestEnv.fresh();
      await env.seedProfile('guard', 'Gazi');
      await env.selectProfile('guard');
      if (chapter > 1) {
        await seedThrough(env, 'guard', chapter - 1);
      }
      final total = lessonCountFor(chapter);
      // Unlock guardian by completing prior lessons in this chapter.
      if (total > 1) {
        await env.seedChapterComplete('guard', chapter, lessons: total - 1);
      }
      await env.pumpApp(tester);
      await openChapterRegion(tester, chapter);
      final guardianCard = find.byKey(Key('lesson-card-$total'));
      await waitFor(tester, guardianCard);
      await tester.ensureVisible(guardianCard);
      await tester.tap(guardianCard);
      await advanceIntro(tester);
      await waitForActivity(tester);
      await env.dispose(tester);
    });
  }
}
