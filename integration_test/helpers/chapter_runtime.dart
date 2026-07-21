import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/widgets/lesson_card.dart';

import 'test_env.dart';

const activityKeys = <String>[
  'activity-place-value',
  'activity-compare',
  'activity-expanded-form',
  'activity-sequence',
  'activity-ordering',
  'activity-choice',
  'activity-fraction',
  'activity-clock',
  'activity-vertical-operation',
  'activity-numeric-entry',
  'activity-safe-fallback',
];

int lessonCountFor(int chapter) {
  if (chapter == 1) return 9;
  if (chapter <= 4) return 6;
  if (chapter <= 7) return 5;
  if (chapter <= 11) return 6;
  return 5;
}

Future<void> seedThrough(TestEnv env, String id, int throughChapter) async {
  for (var ch = 1; ch <= throughChapter; ch++) {
    await env.seedChapterComplete(id, ch, lessons: lessonCountFor(ch));
  }
}

Future<void> openWorldMap(WidgetTester tester) async {
  await waitFor(tester, find.byIcon(Icons.play_arrow));
  await tester.tap(find.byIcon(Icons.map));
  await waitFor(tester, find.byKey(const Key('region-chapter_01')));
}

Future<void> openChapterRegion(WidgetTester tester, int chapter) async {
  final id = 'chapter_${chapter.toString().padLeft(2, '0')}';
  await openWorldMap(tester);
  await scrollUntilFound(tester, find.byKey(Key('region-$id')));
  await tester.tap(find.byKey(Key('region-$id')));
}

Future<void> expectChapterLockedOnMap(WidgetTester tester, int chapter) async {
  final id = 'chapter_${chapter.toString().padLeft(2, '0')}';
  await openWorldMap(tester);
  await scrollUntilFound(tester, find.byKey(Key('region-$id')));
  await tester.tap(find.byKey(Key('region-$id')));
  await expectNever(tester, find.byKey(const Key('chapter-lesson-list')));
}

bool _hasActivity() {
  for (final k in activityKeys) {
    if (find.byKey(Key(k)).evaluate().isNotEmpty) return true;
  }
  return false;
}

Finder _introCta() {
  final elevated = find.byType(ElevatedButton);
  if (elevated.evaluate().isNotEmpty) return elevated;
  final filled = find.byType(FilledButton);
  if (filled.evaluate().isNotEmpty) return filled;
  for (final label in [
    'Next',
    'পরবর্তী',
    'Start Adventure',
    'অভিযান শুরু করো',
  ]) {
    final t = find.text(label);
    if (t.evaluate().isNotEmpty) return t;
  }
  return elevated;
}

/// Advances story + concept screens.
Future<void> advanceIntro(WidgetTester tester) async {
  for (var step = 0; step < 2; step++) {
    if (_hasActivity()) return;
    await waitFor(tester, _introCta(), because: 'intro CTA step ${step + 1}');
    final cta = _introCta();
    await tester.ensureVisible(cta.last);
    await tester.tap(cta.last);
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> waitForActivity(WidgetTester tester) async {
  for (var i = 0; i < 150; i++) {
    if (_hasActivity()) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Timed out waiting for any activity-* key');
}

/// Material AppBar back — never uses [WidgetTester.pageBack] (Cupertino-only).
Future<void> navBack(WidgetTester tester,
    {Finder? until, int maxTaps = 10}) async {
  for (var i = 0; i < maxTaps; i++) {
    if (until != null && until.evaluate().isNotEmpty) return;
    final backIcon = find.byIcon(Icons.arrow_back);
    final backBtn = find.byType(BackButton);
    if (backIcon.evaluate().isNotEmpty) {
      await tester.tap(backIcon.first);
    } else if (backBtn.evaluate().isNotEmpty) {
      await tester.tap(backBtn.first);
    } else {
      break;
    }
    await tester.pump(const Duration(milliseconds: 500));
  }
  if (until != null) {
    await waitFor(tester, until, because: 'navBack until', maxPumps: 80);
  }
}

Future<void> backToChapter(WidgetTester tester) async {
  await navBack(tester, until: find.byKey(const Key('chapter-lesson-list')));
}

Future<void> backToHome(WidgetTester tester) async {
  await navBack(
    tester,
    until: find.byKey(const Key('home-continue')),
    maxTaps: 12,
  );
}

/// Opens a lesson by tapping the visible localized title on the real
/// production [LessonCard]. Does not use coordinates, fixed indices,
/// GoRouter, or repositories to navigate.
Future<void> openLessonByTitle(
  WidgetTester tester, {
  required String expectedTitle,
  required int chapter,
  String? localeLabel,
}) async {
  await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));

  final titleFinder = find.text(expectedTitle);
  for (var i = 0; i < 40 && titleFinder.evaluate().isEmpty; i++) {
    final scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isEmpty) break;
    await tester.drag(scrollable.first, const Offset(0, -240));
    await tester.pump(const Duration(milliseconds: 200));
  }

  if (titleFinder.evaluate().isEmpty) {
    fail(_lessonOpenDiagnostic(
      expectedTitle: expectedTitle,
      chapter: chapter,
      localeLabel: localeLabel,
      tester: tester,
    ));
  }

  await tester.ensureVisible(titleFinder.first);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(titleFinder.first);
  await tester.pump(const Duration(milliseconds: 800));

  // Real lesson route: intro CTA and/or activity keys — not a direct GoRouter jump.
  if (!_hasActivity()) {
    await advanceIntro(tester);
  }
  await waitForActivity(tester);
}

String _lessonOpenDiagnostic({
  required String expectedTitle,
  required int chapter,
  required String? localeLabel,
  required WidgetTester tester,
}) {
  final visible = _visibleLessonTitles();
  final route = _currentRouteHint();
  final pending = tester.takeException()?.toString() ?? 'none';
  return 'Lesson title not found on chapter screen.\n'
      'Expected lesson title: $expectedTitle\n'
      'Visible lesson titles: ${visible.isEmpty ? '(none)' : visible.join(' | ')}\n'
      'Current route: $route\n'
      'Current chapter: $chapter\n'
      'Current locale: ${localeLabel ?? 'unknown'}\n'
      'Pending Flutter exception: $pending';
}

List<String> _visibleLessonTitles() {
  final titles = <String>[];
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget;
    if (widget is! Text) continue;
    final data = widget.data;
    if (data == null || data.trim().isEmpty) continue;
    if (data.length < 4) continue;
    if (data == 'Lessons' ||
        data == 'পাঠ' ||
        data == 'Guardian Challenge' ||
        data == 'অভিভাবক চ্যালেঞ্জ' ||
        data == 'Mastery' ||
        data == 'দক্ষতা') {
      continue;
    }
    titles.add(data);
  }
  return titles.toSet().toList();
}

String _currentRouteHint() {
  if (find.byKey(const Key('chapter-lesson-list')).evaluate().isNotEmpty) {
    return 'chapter-screen (chapter-lesson-list visible)';
  }
  if (find.byKey(const Key('region-chapter_01')).evaluate().isNotEmpty) {
    return 'world-map';
  }
  if (_hasActivity()) return 'lesson-activity';
  return 'unknown (no chapter-lesson-list)';
}

/// Opens every production lesson card in the chapter by localized title.
///
/// Caller must unlock intra-chapter sequence first (seed prior lessons or
/// seed the whole chapter complete) — locked cards have a null [onTap].
Future<void> openEveryLessonToActivity(
  WidgetTester tester, {
  required int expectedLessons,
  required int chapter,
  String localeLabel = 'en',
}) async {
  await waitFor(tester, find.byKey(const Key('chapter-lesson-list')));
  final titles = <String>[];
  for (var seq = 1; seq <= expectedLessons; seq++) {
    final card = find.byKey(Key('lesson-card-$seq'));
    await scrollUntilFound(tester, card);
    titles.add(tester.widget<LessonCard>(card).title);
  }
  for (final title in titles) {
    await openLessonByTitle(
      tester,
      expectedTitle: title,
      chapter: chapter,
      localeLabel: localeLabel,
    );
    await backToChapter(tester);
  }
}

Future<void> submitChoiceAndExpectFeedback(WidgetTester tester) async {
  Finder choice = find.byType(InkWell);
  for (final key in const [
    'activity-choice',
    'activity-fraction',
    'activity-compare',
    'activity-ordering',
  ]) {
    final activity = find.byKey(Key(key));
    if (activity.evaluate().isNotEmpty) {
      final nested =
          find.descendant(of: activity, matching: find.byType(InkWell));
      if (nested.evaluate().isNotEmpty) {
        choice = nested;
        break;
      }
    }
  }
  if (choice.evaluate().isEmpty) return;
  await tester.ensureVisible(choice.first);
  await tester.tap(choice.first);
  await tester.pump(const Duration(milliseconds: 200));
  final check = find.text('Check');
  final checkBn = find.text('যাচাই করো');
  if (check.evaluate().isNotEmpty) {
    await tester.ensureVisible(check);
    await tester.tap(check);
  } else if (checkBn.evaluate().isNotEmpty) {
    await tester.ensureVisible(checkBn);
    await tester.tap(checkBn);
  } else {
    return;
  }
  await tester.pump(const Duration(milliseconds: 500));
  final next = find.text('Next');
  final nextBn = find.text('পরবর্তী');
  expect(next.evaluate().isNotEmpty || nextBn.evaluate().isNotEmpty, isTrue,
      reason: 'feedback Next should appear after submit');
}

Future<void> revealHintIfAvailable(WidgetTester tester) async {
  final hint = find.text('Hint');
  final hintBn = find.text('ইঙ্গিত');
  if (hint.evaluate().isNotEmpty) {
    await tester.tap(hint);
    await tester.pump(const Duration(milliseconds: 300));
  } else if (hintBn.evaluate().isNotEmpty) {
    await tester.tap(hintBn);
    await tester.pump(const Duration(milliseconds: 300));
  }
}
