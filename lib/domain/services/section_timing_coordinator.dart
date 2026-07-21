import 'package:uuid/uuid.dart';

import '../entities/section_timing_session.dart';
import '../services/section_timer.dart';
import '../../data/repositories/sqlite_timing_repository.dart';

/// Coordinates section countdown + persistence (checkpoint writes, not per-tick).
class SectionTimingCoordinator {
  SectionTimingCoordinator({
    required this.repo,
    required this.studentId,
    required this.chapterId,
    required this.lessonId,
    required this.sectionId,
    required this.language,
    required this.targetSeconds,
    String? attemptId,
  }) : attemptId = attemptId ?? const Uuid().v4();

  final SqliteTimingRepository repo;
  final String studentId;
  final String chapterId;
  final String lessonId;
  final String sectionId;
  final String language;
  final int targetSeconds;
  final String attemptId;

  SectionTimer? timer;
  String? sessionId;

  Future<SectionTimer> start() async {
    final existing = await repo.getOpenAttempt(
      studentId: studentId,
      sectionId: sectionId,
      attemptId: attemptId,
    );
    if (existing != null) {
      sessionId = existing.id;
      timer = SectionTimer(
        sectionId: sectionId,
        targetSeconds: existing.targetSeconds,
      );
      // Restore elapsed without replaying wall clock.
      for (var i = 0; i < existing.activeElapsedSeconds; i++) {
        timer!.tick();
      }
      return timer!;
    }
    timer = SectionTimer(sectionId: sectionId, targetSeconds: targetSeconds);
    sessionId = const Uuid().v4();
    await repo.upsert(SectionTimingSession(
      id: sessionId!,
      studentId: studentId,
      chapterId: chapterId,
      lessonId: lessonId,
      sectionId: sectionId,
      attemptId: attemptId,
      startedAt: timer!.startedAt,
      targetSeconds: targetSeconds,
      activeElapsedSeconds: 0,
      pausedSeconds: 0,
      overtimeSeconds: 0,
      completionResult: 'pending',
      accuracy: 0,
      hintsUsed: 0,
      language: language,
    ));
    return timer!;
  }

  Future<void> checkpoint() async {
    final t = timer;
    final id = sessionId;
    if (t == null || id == null) return;
    try {
      final existing = await repo.getById(id);
      if (existing == null) return;
      await repo.upsert(existing.copyWith(
        activeElapsedSeconds: t.activeElapsedSeconds,
        pausedSeconds: t.pausedSeconds,
        overtimeSeconds: t.overtimeSeconds,
      ));
    } catch (_) {
      // Ignore closed-DB / disposed races during test teardown or navigation.
    }
  }

  Future<SectionTimingSession?> complete({
    required double accuracy,
    required int hintsUsed,
  }) async {
    final t = timer;
    final id = sessionId;
    if (t == null || id == null) return null;
    t.complete();
    try {
      final existing = await repo.getById(id);
      if (existing == null) return null;
      if (existing.completionResult == 'completed') return existing;
      final done = existing.copyWith(
        completedAt: t.completedAt,
        activeElapsedSeconds: t.activeElapsedSeconds,
        pausedSeconds: t.pausedSeconds,
        overtimeSeconds: t.overtimeSeconds,
        completionResult: 'completed',
        accuracy: accuracy,
        hintsUsed: hintsUsed,
      );
      await repo.upsert(done);
      return done;
    } catch (_) {
      return null;
    }
  }
}

/// Aggregates timing for parent / final reports.
class TimeAnalytics {
  static int totalActive(List<SectionTimingSession> sessions) => sessions
      .where((s) => s.completionResult == 'completed')
      .fold(0, (a, s) => a + s.activeElapsedSeconds);

  static int overtimeCount(List<SectionTimingSession> sessions) => sessions
      .where((s) => s.completionResult == 'completed' && s.overtimeSeconds > 0)
      .length;

  static double averageActive(List<SectionTimingSession> sessions) {
    final done =
        sessions.where((s) => s.completionResult == 'completed').toList();
    if (done.isEmpty) return 0;
    return totalActive(done) / done.length;
  }

  static int guardianActive(List<SectionTimingSession> sessions) => sessions
      .where((s) =>
          s.completionResult == 'completed' && s.sectionId.contains('guardian'))
      .fold(0, (a, s) => a + s.activeElapsedSeconds);
}
