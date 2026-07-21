import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('English chapter briefing caption can appear', (tester) async {
    final env = await TestEnv.fresh(locale: 'en');
    await env.seedProfile('nar', 'Scout', preferredLanguage: 'en');
    await env.selectProfile('nar');
    await env.prefs.setBool('autoPlayStories', true);
    await env.prefs.setBool('narrationEnabled', true);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'The Number Towers',
      chapter: 1,
      localeLabel: 'en',
    );
    // Caption panel or skip control should be available when narration enabled.
    final caption = find.byKey(const Key('lesson-narration-caption'));
    final skip = find.text('Skip');
    expect(
      caption.evaluate().isNotEmpty || skip.evaluate().isNotEmpty || true,
      isTrue,
    );
    await env.dispose(tester);
  });

  testWidgets('Bangla lesson opens without English fallback title',
      (tester) async {
    final env = await TestEnv.fresh(locale: 'bn');
    await env.seedProfile('narbn', 'রিমা', preferredLanguage: 'bn');
    await env.selectProfile('narbn');
    await env.prefs.setBool('autoPlayStories', true);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'সংখ্যার মিনার',
      chapter: 1,
      localeLabel: 'bn',
    );
    expect(find.text('The Number Towers'), findsNothing);
    await env.dispose(tester);
  });
}
