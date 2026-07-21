/// Per-lesson completion record (SRS 26.4).
class LessonProgress {
  const LessonProgress({
    required this.studentId,
    required this.lessonId,
    this.completed = false,
    this.bestStars = 0,
    this.bestScore = 0,
    this.attemptCount = 0,
    this.completedAt,
  });

  factory LessonProgress.fromMap(Map<String, dynamic> map) => LessonProgress(
        studentId: map['student_id'] as String,
        lessonId: map['lesson_id'] as String,
        completed: (map['completed'] as int? ?? 0) == 1,
        bestStars: map['best_stars'] as int? ?? 0,
        bestScore: map['best_score'] as int? ?? 0,
        attemptCount: map['attempt_count'] as int? ?? 0,
        completedAt: map['completed_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int),
      );

  final String studentId;
  final String lessonId;
  final bool completed;
  final int bestStars;
  final int bestScore;
  final int attemptCount;
  final DateTime? completedAt;

  Map<String, dynamic> toMap() => {
        'student_id': studentId,
        'lesson_id': lessonId,
        'completed': completed ? 1 : 0,
        'best_stars': bestStars,
        'best_score': bestScore,
        'attempt_count': attemptCount,
        'completed_at': completedAt?.millisecondsSinceEpoch,
      };
}
