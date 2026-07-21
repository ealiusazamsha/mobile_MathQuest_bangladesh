import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/services/section_timer.dart';
import 'package:mathquest_bangladesh/domain/services/section_timing_coordinator.dart';
import 'package:mathquest_bangladesh/domain/entities/section_timing_session.dart';

void main() {
  group('SectionTimer', () {
    test('initializes countdown', () {
      final t = SectionTimer(sectionId: 'a', targetSeconds: 10);
      expect(t.remainingSeconds, 10);
      expect(t.activeElapsedSeconds, 0);
      expect(t.isPaused, isFalse);
    });

    test('ticks and reaches overtime without auto-complete', () {
      final t = SectionTimer(sectionId: 'a', targetSeconds: 3);
      t.tick();
      t.tick();
      t.tick();
      expect(t.targetReached, isTrue);
      expect(t.remainingSeconds, 0);
      t.tick();
      expect(t.overtimeSeconds, 1);
      expect(t.isCompleted, isFalse);
    });

    test('pause and resume exclude paused wall time from active', () {
      final clock = DateTime(2026, 1, 1, 12);
      final t = SectionTimer(sectionId: 'a', targetSeconds: 100, clock: clock);
      t.tick(5);
      t.pause();
      t.debugSetClock(clock.add(const Duration(seconds: 20)));
      t.resume();
      expect(t.activeElapsedSeconds, 5);
      expect(t.pausedSeconds, 20);
      t.tick(2);
      expect(t.activeElapsedSeconds, 7);
    });

    test('snapshot restore', () {
      final t = SectionTimer(sectionId: 'x', targetSeconds: 50);
      t.tick(12);
      final again = SectionTimer.fromSnapshot(t.toSnapshot());
      expect(again.activeElapsedSeconds, 12);
      expect(again.remainingSeconds, 38);
    });

    test('no negative time on complete', () {
      final t = SectionTimer(sectionId: 'a', targetSeconds: 2);
      t.complete();
      expect(t.activeElapsedSeconds, greaterThanOrEqualTo(0));
      expect(t.isCompleted, isTrue);
    });
  });

  group('TimeFormat', () {
    test('english and bangla', () {
      expect(TimeFormat.en(78), contains('1 minute'));
      expect(TimeFormat.bn(78), contains('মিনিট'));
      expect(TimeFormat.mmss(65, banglaDigits: true), '০১:০৫');
    });
  });

  group('TimeAnalytics', () {
    test('aggregates completed sessions only', () {
      final sessions = [
        SectionTimingSession(
          id: '1',
          studentId: 'a',
          chapterId: 'c',
          lessonId: 'l',
          sectionId: 'lesson_guided',
          attemptId: '1',
          startedAt: DateTime(2026),
          completedAt: DateTime(2026),
          targetSeconds: 100,
          activeElapsedSeconds: 40,
          pausedSeconds: 0,
          overtimeSeconds: 0,
          completionResult: 'completed',
          accuracy: 1,
          hintsUsed: 0,
          language: 'en',
        ),
        SectionTimingSession(
          id: '2',
          studentId: 'a',
          chapterId: 'c',
          lessonId: 'l',
          sectionId: 'guardian_assessment',
          attemptId: '2',
          startedAt: DateTime(2026),
          targetSeconds: 100,
          activeElapsedSeconds: 10,
          pausedSeconds: 0,
          overtimeSeconds: 5,
          completionResult: 'pending',
          accuracy: 0,
          hintsUsed: 0,
          language: 'en',
        ),
        SectionTimingSession(
          id: '3',
          studentId: 'a',
          chapterId: 'c',
          lessonId: 'l',
          sectionId: 'guardian_assessment',
          attemptId: '3',
          startedAt: DateTime(2026),
          completedAt: DateTime(2026),
          targetSeconds: 100,
          activeElapsedSeconds: 55,
          pausedSeconds: 0,
          overtimeSeconds: 5,
          completionResult: 'completed',
          accuracy: 0.8,
          hintsUsed: 1,
          language: 'en',
        ),
      ];
      expect(TimeAnalytics.totalActive(sessions), 95);
      expect(TimeAnalytics.overtimeCount(sessions), 1);
      expect(TimeAnalytics.guardianActive(sessions), 55);
    });
  });
}
