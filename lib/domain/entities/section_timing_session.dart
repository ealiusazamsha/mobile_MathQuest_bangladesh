/// Persisted timing attempt for one timed learning section.
class SectionTimingSession {
  const SectionTimingSession({
    required this.id,
    required this.studentId,
    required this.chapterId,
    required this.lessonId,
    required this.sectionId,
    required this.attemptId,
    required this.startedAt,
    this.completedAt,
    required this.targetSeconds,
    required this.activeElapsedSeconds,
    required this.pausedSeconds,
    required this.overtimeSeconds,
    required this.completionResult,
    required this.accuracy,
    required this.hintsUsed,
    required this.language,
    this.deviceSessionId,
  });

  final String id;
  final String studentId;
  final String chapterId;
  final String lessonId;
  final String sectionId;
  final String attemptId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int targetSeconds;
  final int activeElapsedSeconds;
  final int pausedSeconds;
  final int overtimeSeconds;

  /// pending | completed | abandoned
  final String completionResult;
  final double accuracy;
  final int hintsUsed;
  final String language;
  final String? deviceSessionId;

  SectionTimingSession copyWith({
    DateTime? completedAt,
    int? activeElapsedSeconds,
    int? pausedSeconds,
    int? overtimeSeconds,
    String? completionResult,
    double? accuracy,
    int? hintsUsed,
  }) =>
      SectionTimingSession(
        id: id,
        studentId: studentId,
        chapterId: chapterId,
        lessonId: lessonId,
        sectionId: sectionId,
        attemptId: attemptId,
        startedAt: startedAt,
        completedAt: completedAt ?? this.completedAt,
        targetSeconds: targetSeconds,
        activeElapsedSeconds: activeElapsedSeconds ?? this.activeElapsedSeconds,
        pausedSeconds: pausedSeconds ?? this.pausedSeconds,
        overtimeSeconds: overtimeSeconds ?? this.overtimeSeconds,
        completionResult: completionResult ?? this.completionResult,
        accuracy: accuracy ?? this.accuracy,
        hintsUsed: hintsUsed ?? this.hintsUsed,
        language: language,
        deviceSessionId: deviceSessionId,
      );
}
