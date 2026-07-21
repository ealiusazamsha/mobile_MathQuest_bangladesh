import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mathquest_bangladesh/core/branding/resilient_solutions.dart';

import 'helpers/chapter_runtime.dart';
import 'helpers/test_env.dart';

/// Bangla Android route coverage (seeded locale + real production UI).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Bangla first-launch language + profile creation reaches home',
      (tester) async {
    final env = await TestEnv.fresh(locale: 'en');
    await env.pumpApp(tester);
    await waitFor(tester, find.text('বাংলা'), maxPumps: 200);
    expect(find.text('English'), findsWidgets);
    await tester.tap(find.text('বাংলা'));
    await tester.pump(const Duration(milliseconds: 800));
    await waitFor(tester, find.text('পরবর্তী'), maxPumps: 200);
    await tester.tap(find.text('পরবর্তী'));
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.text('ডাকনাম'), maxPumps: 120);
    await tester.enterText(find.byType(TextField).first, 'রিমা');
    await tester.pump(const Duration(milliseconds: 300));
    await waitFor(tester, find.text('অভিযান শুরু করো'), maxPumps: 80);
    await tester.tap(find.text('অভিযান শুরু করো'));
    await waitFor(tester, find.text('চালিয়ে যাও'), maxPumps: 200);
    expect(find.text('Continue'), findsNothing);
    await env.dispose(tester);
  });

  testWidgets('Bangla home, world map, chapter titles 1–14, final crystal',
      (tester) async {
    final env = await TestEnv.fresh(locale: 'bn');
    await env.seedProfile('bn1', 'রিমা', preferredLanguage: 'bn');
    await env.selectProfile('bn1');
    await seedThrough(env, 'bn1', 14);
    await env.pumpApp(tester);
    await waitFor(tester, find.text('চালিয়ে যাও'));
    expect(find.text('বিশ্ব মানচিত্র'), findsWidgets);
    expect(find.text('Continue'), findsNothing);

    await tester.tap(find.byIcon(Icons.map));
    await waitFor(tester, find.text('সংখ্যার রাজ্য'));
    await waitFor(tester, find.byKey(const Key('final-game-complete')),
        maxPumps: 200);
    expect(find.textContaining('জ্ঞানের স্ফটিক'), findsWidgets);

    const regions = <String>[
      'সংখ্যা উপত্যকা',
      'যোগ গ্রাম',
      'গুণের বন',
      'ভাগ বন্দর',
      'প্রক্রিয়ার রাজ্য',
      'প্রতীক মন্দির',
      'উৎপাদক কারখানা',
      'ভগ্নাংশ দ্বীপপুঞ্জ',
      'দশমিক বাজার',
      'পরিমাপ কর্মশালা',
      'সময় নগরী',
      'উপাত্ত বাগান',
      'কোণ গবেষণাগার',
      'ত্রিভুজ পর্বত',
    ];
    for (var i = 0; i < regions.length; i++) {
      final id = 'chapter_${(i + 1).toString().padLeft(2, '0')}';
      await scrollUntilFound(tester, find.byKey(Key('region-$id')));
      expect(find.text(regions[i]), findsWidgets,
          reason: 'Bangla region label for $id');
    }
    await env.dispose(tester);
  });

  testWidgets(
      'Bangla lesson prompts, choices, hints, numeric, About, Achievements',
      (tester) async {
    final env = await TestEnv.fresh(locale: 'bn');
    await env.seedProfile('bn2', 'রিমা', preferredLanguage: 'bn');
    await env.selectProfile('bn2');
    // Unlock lessons 2 (choice) and 7 (numeric) before opening UI.
    await env.seedChapterComplete('bn2', 1, lessons: 6);
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.map));
    await openChapterRegion(tester, 1);
    await openLessonByTitle(
      tester,
      expectedTitle: 'কথা বলা পাথর',
      chapter: 1,
      localeLabel: 'bn',
    );
    expect(find.text('The Talking Stones'), findsNothing);
    expect(find.byKey(const Key('activity-choice')), findsOneWidget);

    for (var h = 0; h < 3; h++) {
      final hint = find.text('ইঙ্গিত');
      if (hint.evaluate().isEmpty) break;
      await tester.ensureVisible(hint.first);
      await tester.tap(hint.first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Hint'), findsNothing);

    await submitChoiceAndExpectFeedback(tester);
    final feedbackBn = find.text('সাবাশ!').evaluate().isNotEmpty ||
        find.text('ভালো চেষ্টা। আবার চেষ্টা করি।').evaluate().isNotEmpty ||
        find.text('পরবর্তী').evaluate().isNotEmpty;
    expect(feedbackBn, isTrue, reason: 'Bangla feedback or next after submit');

    await backToChapter(tester);
    await openLessonByTitle(
      tester,
      expectedTitle: 'প্রতিবেশী সংখ্যা',
      chapter: 1,
      localeLabel: 'bn',
    );
    expect(find.byKey(const Key('activity-numeric-entry')), findsOneWidget);
    expect(find.text('Neighbour Numbers'), findsNothing);

    await backToHome(tester);
    await waitFor(tester, find.byKey(const Key('home-achievements')));
    await tester.ensureVisible(find.byKey(const Key('home-achievements')));
    await tester.tap(find.byKey(const Key('home-achievements')),
        warnIfMissed: false);
    await waitFor(tester, find.byKey(const Key('achievements-list')));
    expect(find.text('অর্জনসমূহ'), findsWidgets);

    await navBack(tester, until: find.byKey(const Key('home-settings')));
    await tester.tap(find.byKey(const Key('home-settings')));
    await waitFor(tester, find.byKey(const Key('settings-about-legal')));
    await tester.ensureVisible(find.byKey(const Key('settings-about-legal')));
    expect(find.text('সম্পর্কে ও আইনগত'), findsWidgets);
    await tester.tap(find.byKey(const Key('settings-about-legal')));
    await waitFor(tester, find.byKey(const Key('about-legal-screen')));
    expect(find.text(ResilientSolutions.copyrightBn), findsWidgets);
    expect(find.text(ResilientSolutions.developedByBn), findsOneWidget);
    await env.dispose(tester);
  });

  testWidgets('Bangla Guardian challenge opens activity', (tester) async {
    final env = await TestEnv.fresh(locale: 'bn');
    await env.seedProfile('bn3', 'রিমা', preferredLanguage: 'bn');
    await env.selectProfile('bn3');
    await env.seedChapterComplete('bn3', 1, lessons: 8);
    await env.pumpApp(tester);
    await openChapterRegion(tester, 1);
    await waitFor(tester, find.text('অভিভাবক চ্যালেঞ্জ'));
    await scrollUntilFound(tester, find.byKey(const Key('lesson-card-9')));
    await tester.tap(find.byKey(const Key('lesson-card-9')));
    await advanceIntro(tester);
    await waitForActivity(tester);
    expect(find.text('Guardian Challenge'), findsNothing);
    await env.dispose(tester);
  });

  testWidgets('Bangla Parent Dashboard + gate', (tester) async {
    final env = await TestEnv.fresh(locale: 'bn');
    await env.seedProfile('bn4', 'রিমা', preferredLanguage: 'bn');
    await env.selectProfile('bn4');
    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.settings));
    await tester.tap(find.byIcon(Icons.settings));
    await waitFor(tester, find.byKey(const Key('settings-about-legal')));
    final parent = find.text('অভিভাবক ড্যাশবোর্ড');
    await tester.ensureVisible(parent.last);
    await tester.tap(parent.last);
    await tester.pump(const Duration(milliseconds: 600));
    await waitFor(tester, find.byType(AlertDialog), maxPumps: 80);
    await waitFor(tester, find.byType(TextField), maxPumps: 40);
    final joined = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .join(' ');
    final match = RegExp(r'(\d+)\D+(\d+)').firstMatch(joined);
    expect(match, isNotNull, reason: 'gate digits in: $joined');
    final a = int.parse(match!.group(1)!);
    final b = int.parse(match.group(2)!);
    await tester.enterText(find.byType(TextField).first, '${a * b}');
    await tester.tap(find.text('নিশ্চিত করুন').last);
    await waitFor(tester, find.byKey(const Key('parent-about-legal')));
    await env.dispose(tester);
  });
}
