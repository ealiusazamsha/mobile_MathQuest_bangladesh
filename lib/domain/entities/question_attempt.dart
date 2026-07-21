/// One answered question (SRS 26.5). Enables mistake review and analytics.
class QuestionAttempt {
  const QuestionAttempt({
    required this.id,
    required this.studentId,
    required this.lessonId,
    required this.skillId,
    required this.difficulty,
    required this.questionSeed,
    required this.generatorId,
    required this.submittedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.hintCount,
    required this.responseTimeMs,
    required this.attemptedAt,
  });

  factory QuestionAttempt.fromMap(Map<String, dynamic> map) => QuestionAttempt(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        lessonId: map['lesson_id'] as String,
        skillId: map['skill_id'] as String,
        difficulty: map['difficulty'] as int,
        questionSeed: map['question_seed'] as int,
        generatorId: map['generator_id'] as String,
        submittedAnswer: map['submitted_answer'] as String,
        correctAnswer: map['correct_answer'] as String,
        isCorrect: (map['is_correct'] as int) == 1,
        hintCount: map['hint_count'] as int,
        responseTimeMs: map['response_time_ms'] as int,
        attemptedAt:
            DateTime.fromMillisecondsSinceEpoch(map['attempted_at'] as int),
      );

  final String id;
  final String studentId;
  final String lessonId;
  final String skillId;
  final int difficulty;
  final int questionSeed;
  final String generatorId;
  final String submittedAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final int hintCount;
  final int responseTimeMs;
  final DateTime attemptedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'student_id': studentId,
        'lesson_id': lessonId,
        'skill_id': skillId,
        'difficulty': difficulty,
        'question_seed': questionSeed,
        'generator_id': generatorId,
        'submitted_answer': submittedAnswer,
        'correct_answer': correctAnswer,
        'is_correct': isCorrect ? 1 : 0,
        'hint_count': hintCount,
        'response_time_ms': responseTimeMs,
        'attempted_at': attemptedAt.millisecondsSinceEpoch,
      };
}
