import '../entities/lesson_progress.dart';
import '../entities/question_attempt.dart';
import '../entities/reward_transaction.dart';
import '../entities/skill_progress.dart';

abstract class ProgressRepository {
  Future<SkillProgress> getSkillProgress(String studentId, String skillId);
  Future<List<SkillProgress>> getAllSkillProgress(String studentId);
  Future<void> upsertSkillProgress(SkillProgress progress);

  Future<LessonProgress?> getLessonProgress(String studentId, String lessonId);
  Future<List<LessonProgress>> getAllLessonProgress(String studentId);
  Future<void> upsertLessonProgress(LessonProgress progress);

  Future<void> insertAttempt(QuestionAttempt attempt);
  Future<List<QuestionAttempt>> getRecentAttempts(
      String studentId, String skillId, int limit);
  Future<List<QuestionAttempt>> getMistakes(String studentId, int limit);

  Future<void> insertReward(RewardTransaction reward);
  Future<List<RewardTransaction>> getRewards(String studentId, int limit);

  /// Deletes all progress rows for one student (FR-024 safe reset).
  Future<void> resetStudent(String studentId);
}
