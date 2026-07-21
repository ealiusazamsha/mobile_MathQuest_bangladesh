import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uuid/uuid.dart';

import 'package:mathquest_bangladesh/domain/entities/section_timing_session.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_timing_repository.dart';

import 'helpers/test_env.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parent dashboard shows timing analytics for active profile only',
      (tester) async {
    final env = await TestEnv.fresh();
    await env.seedProfile('ta', 'Anika');
    await env.seedProfile('tb', 'Borna');
    await env.selectProfile('ta');
    final timing = SqliteTimingRepository(env.db.db);
    await timing.upsert(SectionTimingSession(
      id: const Uuid().v4(),
      studentId: 'ta',
      chapterId: 'chapter_01',
      lessonId: 'lesson_01_01',
      sectionId: 'lesson_guided',
      attemptId: 'a1',
      startedAt: DateTime(2026, 1, 1),
      completedAt: DateTime(2026, 1, 1, 0, 4),
      targetSeconds: 180,
      activeElapsedSeconds: 200,
      pausedSeconds: 0,
      overtimeSeconds: 20,
      completionResult: 'completed',
      accuracy: 0.9,
      hintsUsed: 1,
      language: 'en',
    ));
    await timing.upsert(SectionTimingSession(
      id: const Uuid().v4(),
      studentId: 'tb',
      chapterId: 'chapter_01',
      lessonId: 'lesson_01_01',
      sectionId: 'lesson_guided',
      attemptId: 'b1',
      startedAt: DateTime(2026, 1, 1),
      completedAt: DateTime(2026, 1, 1, 0, 10),
      targetSeconds: 180,
      activeElapsedSeconds: 999,
      pausedSeconds: 0,
      overtimeSeconds: 0,
      completionResult: 'completed',
      accuracy: 1,
      hintsUsed: 0,
      language: 'en',
    ));

    await env.pumpApp(tester);
    await waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.ensureVisible(find.text('Parent Dashboard'));
    await tester.tap(find.text('Parent Dashboard'));
    await waitFor(tester, find.textContaining('×'));
    final prompt = tester
        .widget<Text>(find.textContaining('To continue, solve').first)
        .data!;
    final m = RegExp(r'(\d+)\s*×\s*(\d+)').firstMatch(prompt)!;
    final product = int.parse(m.group(1)!) * int.parse(m.group(2)!);
    await tester.enterText(find.byType(TextField).last, '$product');
    await tester.tap(find.text('Confirm'));
    await waitFor(tester, find.byKey(const Key('parent-time-analytics')));
    expect(find.textContaining('999'), findsNothing);
    await env.dispose(tester);
  });
}
