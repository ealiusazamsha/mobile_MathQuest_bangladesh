/// Per-skill performance record (SRS 14.1, 26.3).
class SkillProgress {
  const SkillProgress({
    required this.studentId,
    required this.skillId,
    this.attemptCount = 0,
    this.correctCount = 0,
    this.firstAttemptCorrectCount = 0,
    this.hintCount = 0,
    this.averageResponseTimeMs = 0,
    this.consecutiveCorrect = 0,
    this.consecutiveIncorrect = 0,
    this.masteryScore = 0,
    this.difficultyLevel = 1,
    this.lastPractisedAt,
  });

  factory SkillProgress.fromMap(Map<String, dynamic> map) => SkillProgress(
        studentId: map['student_id'] as String,
        skillId: map['skill_id'] as String,
        attemptCount: map['attempt_count'] as int? ?? 0,
        correctCount: map['correct_count'] as int? ?? 0,
        firstAttemptCorrectCount:
            map['first_attempt_correct_count'] as int? ?? 0,
        hintCount: map['hint_count'] as int? ?? 0,
        averageResponseTimeMs: map['average_response_time_ms'] as int? ?? 0,
        consecutiveCorrect: map['consecutive_correct'] as int? ?? 0,
        consecutiveIncorrect: map['consecutive_incorrect'] as int? ?? 0,
        masteryScore: map['mastery_score'] as int? ?? 0,
        difficultyLevel: map['difficulty_level'] as int? ?? 1,
        lastPractisedAt: map['last_practised_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                map['last_practised_at'] as int),
      );

  final String studentId;
  final String skillId;
  final int attemptCount;
  final int correctCount;
  final int firstAttemptCorrectCount;
  final int hintCount;
  final int averageResponseTimeMs;
  final int consecutiveCorrect;
  final int consecutiveIncorrect;

  /// 0-100 (SRS 14.2).
  final int masteryScore;

  /// 1-3 (SRS 14.3).
  final int difficultyLevel;
  final DateTime? lastPractisedAt;

  double get accuracy => attemptCount == 0 ? 0 : correctCount / attemptCount;

  SkillProgress copyWith({
    int? attemptCount,
    int? correctCount,
    int? firstAttemptCorrectCount,
    int? hintCount,
    int? averageResponseTimeMs,
    int? consecutiveCorrect,
    int? consecutiveIncorrect,
    int? masteryScore,
    int? difficultyLevel,
    DateTime? lastPractisedAt,
  }) =>
      SkillProgress(
        studentId: studentId,
        skillId: skillId,
        attemptCount: attemptCount ?? this.attemptCount,
        correctCount: correctCount ?? this.correctCount,
        firstAttemptCorrectCount:
            firstAttemptCorrectCount ?? this.firstAttemptCorrectCount,
        hintCount: hintCount ?? this.hintCount,
        averageResponseTimeMs:
            averageResponseTimeMs ?? this.averageResponseTimeMs,
        consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
        consecutiveIncorrect: consecutiveIncorrect ?? this.consecutiveIncorrect,
        masteryScore: masteryScore ?? this.masteryScore,
        difficultyLevel: difficultyLevel ?? this.difficultyLevel,
        lastPractisedAt: lastPractisedAt ?? this.lastPractisedAt,
      );

  Map<String, dynamic> toMap() => {
        'student_id': studentId,
        'skill_id': skillId,
        'attempt_count': attemptCount,
        'correct_count': correctCount,
        'first_attempt_correct_count': firstAttemptCorrectCount,
        'hint_count': hintCount,
        'average_response_time_ms': averageResponseTimeMs,
        'consecutive_correct': consecutiveCorrect,
        'consecutive_incorrect': consecutiveIncorrect,
        'mastery_score': masteryScore,
        'difficulty_level': difficultyLevel,
        'last_practised_at': lastPractisedAt?.millisecondsSinceEpoch,
      };
}
