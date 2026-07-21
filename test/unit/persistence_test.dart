import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_profile_repository.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_progress_repository.dart';
import 'package:mathquest_bangladesh/domain/entities/lesson_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/question_attempt.dart';
import 'package:mathquest_bangladesh/domain/entities/reward_transaction.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Save/restore lifecycle tests (SRS FR-012, FR-022, FR-024) using an
/// in-memory sqlite database via sqflite_common_ffi.
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late AppDatabase db;
  late SqliteProfileRepository profiles;
  late SqliteProgressRepository progress;

  StudentProfile profile(String id, String name) => StudentProfile(
        id: id,
        nickname: name,
        avatarIndex: 0,
        preferredLanguage: 'bn',
        createdAt: DateTime(2026),
        lastActiveAt: DateTime(2026),
      );

  setUp(() async {
    db = await AppDatabase.open(overridePath: inMemoryDatabasePath);
    profiles = SqliteProfileRepository(db);
    progress = SqliteProgressRepository(db);
  });

  tearDown(() => db.close());

  test('profiles persist and reload', () async {
    await profiles.create(profile('s1', 'Ayan'));
    await profiles.create(profile('s2', 'Mim'));
    final all = await profiles.getAll();
    expect(all.length, 2);
    expect((await profiles.getById('s1'))!.nickname, 'Ayan');
  });

  test('nicknames are sanitized on create (SRS 31)', () async {
    await profiles.create(profile('s1', '  <script>x  '));
    final saved = await profiles.getById('s1');
    expect(saved!.nickname.contains('<'), isFalse);
  });

  test('two students keep fully isolated progress', () async {
    await profiles.create(profile('s1', 'Ayan'));
    await profiles.create(profile('s2', 'Mim'));

    await progress.upsertSkillProgress(const SkillProgress(
        studentId: 's1',
        skillId: 'NUM.PLACE_VALUE',
        attemptCount: 5,
        correctCount: 4,
        masteryScore: 70));
    await progress.upsertLessonProgress(const LessonProgress(
        studentId: 's1',
        lessonId: 'lesson_01_01',
        completed: true,
        bestStars: 3));

    expect(await progress.getAllSkillProgress('s2'), isEmpty);
    expect(await progress.getAllLessonProgress('s2'), isEmpty);
    final s1Skill = await progress.getSkillProgress('s1', 'NUM.PLACE_VALUE');
    expect(s1Skill.attemptCount, 5);
  });

  test('attempts, rewards and totals survive close + reopen', () async {
    final path = 'test_restart_${DateTime.now().microsecondsSinceEpoch}.db';
    var db2 = await AppDatabase.open(overridePath: path);
    var repo = SqliteProgressRepository(db2);
    var prof = SqliteProfileRepository(db2);
    await prof.create(profile('s1', 'Ayan'));
    await repo.insertAttempt(QuestionAttempt(
        id: 'a1',
        studentId: 's1',
        lessonId: 'lesson_01_01',
        skillId: 'NUM.PLACE_VALUE',
        difficulty: 2,
        questionSeed: 42,
        generatorId: 'NUM.PLACE_VALUE',
        submittedAnswer: '4527',
        correctAnswer: '4527',
        isCorrect: true,
        hintCount: 0,
        responseTimeMs: 9000,
        attemptedAt: DateTime(2026)));
    await repo.insertReward(RewardTransaction(
        id: 'r1',
        studentId: 's1',
        rewardType: 'coins',
        amount: 50,
        reason: 'lesson_completed',
        sourceId: 'lesson_01_01',
        createdAt: DateTime(2026)));
    await prof.update(
        (await prof.getById('s1'))!.copyWith(totalCoins: 50, totalXp: 80));
    await db2.close();

    db2 = await AppDatabase.open(overridePath: path);
    repo = SqliteProgressRepository(db2);
    prof = SqliteProfileRepository(db2);
    final restored = await prof.getById('s1');
    expect(restored!.totalCoins, 50);
    expect(restored.totalXp, 80);
    final attempts = await repo.getRecentAttempts('s1', 'NUM.PLACE_VALUE', 10);
    expect(attempts.length, 1);
    expect(attempts.first.questionSeed, 42);
    expect((await repo.getRewards('s1', 10)).single.amount, 50);
    await db2.close();
    await databaseFactory.deleteDatabase(path);
  });

  test('reset removes one student only, others intact', () async {
    await profiles.create(profile('s1', 'Ayan'));
    await profiles.create(profile('s2', 'Mim'));
    for (final id in ['s1', 's2']) {
      await progress.upsertSkillProgress(SkillProgress(
          studentId: id, skillId: 'NUM.COMPARE', attemptCount: 3));
    }
    await progress.resetStudent('s1');
    expect(await progress.getAllSkillProgress('s1'), isEmpty);
    expect((await progress.getAllSkillProgress('s2')).length, 1);
    expect((await profiles.getAll()).length, 2,
        reason: 'reset clears progress, not profiles');
  });

  test('deleting a profile cascades its progress rows', () async {
    await profiles.create(profile('s1', 'Ayan'));
    await progress.upsertSkillProgress(const SkillProgress(
        studentId: 's1', skillId: 'NUM.COMPARE', attemptCount: 3));
    await profiles.delete('s1');
    expect(await progress.getAllSkillProgress('s1'), isEmpty);
  });
}
