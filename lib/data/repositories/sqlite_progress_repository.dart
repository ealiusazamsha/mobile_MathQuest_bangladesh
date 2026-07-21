import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/question_attempt.dart';
import '../../domain/entities/reward_transaction.dart';
import '../../domain/entities/skill_progress.dart';
import '../../domain/repositories/progress_repository.dart';
import '../database/app_database.dart';

class SqliteProgressRepository implements ProgressRepository {
  SqliteProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Future<SkillProgress> getSkillProgress(
      String studentId, String skillId) async {
    final rows = await _db.db.query('skill_progress',
        where: 'student_id = ? AND skill_id = ?',
        whereArgs: [studentId, skillId]);
    if (rows.isEmpty) {
      return SkillProgress(studentId: studentId, skillId: skillId);
    }
    return SkillProgress.fromMap(rows.first);
  }

  @override
  Future<List<SkillProgress>> getAllSkillProgress(String studentId) async {
    final rows = await _db.db.query('skill_progress',
        where: 'student_id = ?', whereArgs: [studentId]);
    return rows.map(SkillProgress.fromMap).toList();
  }

  @override
  Future<void> upsertSkillProgress(SkillProgress progress) async {
    await _db.db.insert('skill_progress', progress.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<LessonProgress?> getLessonProgress(
      String studentId, String lessonId) async {
    final rows = await _db.db.query('lesson_progress',
        where: 'student_id = ? AND lesson_id = ?',
        whereArgs: [studentId, lessonId]);
    return rows.isEmpty ? null : LessonProgress.fromMap(rows.first);
  }

  @override
  Future<List<LessonProgress>> getAllLessonProgress(String studentId) async {
    final rows = await _db.db.query('lesson_progress',
        where: 'student_id = ?', whereArgs: [studentId]);
    return rows.map(LessonProgress.fromMap).toList();
  }

  @override
  Future<void> upsertLessonProgress(LessonProgress progress) async {
    await _db.db.insert('lesson_progress', progress.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> insertAttempt(QuestionAttempt attempt) async {
    await _db.db.insert('question_attempts', attempt.toMap());
  }

  @override
  Future<List<QuestionAttempt>> getRecentAttempts(
      String studentId, String skillId, int limit) async {
    final rows = await _db.db.query('question_attempts',
        where: 'student_id = ? AND skill_id = ?',
        whereArgs: [studentId, skillId],
        orderBy: 'attempted_at DESC',
        limit: limit);
    return rows.map(QuestionAttempt.fromMap).toList();
  }

  @override
  Future<List<QuestionAttempt>> getMistakes(String studentId, int limit) async {
    final rows = await _db.db.query('question_attempts',
        where: 'student_id = ? AND is_correct = 0',
        whereArgs: [studentId],
        orderBy: 'attempted_at DESC',
        limit: limit);
    return rows.map(QuestionAttempt.fromMap).toList();
  }

  @override
  Future<void> insertReward(RewardTransaction reward) async {
    // Ignore duplicate primary keys so one-time awards (e.g. final crystal)
    // remain idempotent under rapid taps / relaunch races.
    await _db.db.insert(
      'reward_transactions',
      reward.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<List<RewardTransaction>> getRewards(
      String studentId, int limit) async {
    final rows = await _db.db.query('reward_transactions',
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'created_at DESC',
        limit: limit);
    return rows.map(RewardTransaction.fromMap).toList();
  }

  @override
  Future<void> resetStudent(String studentId) async {
    await _db.db.transaction((txn) async {
      for (final table in [
        'skill_progress',
        'lesson_progress',
        'question_attempts',
        'reward_transactions',
      ]) {
        await txn
            .delete(table, where: 'student_id = ?', whereArgs: [studentId]);
      }
    });
  }
}
