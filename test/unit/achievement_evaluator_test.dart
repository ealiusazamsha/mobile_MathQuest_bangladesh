import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/chapter.dart';
import 'package:mathquest_bangladesh/domain/entities/lesson_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/reward_transaction.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:mathquest_bangladesh/domain/services/achievement_evaluator.dart';

void main() {
  const evaluator = AchievementEvaluator();

  final chapters = [
    for (var i = 1; i <= 2; i++)
      Chapter(
        id: 'chapter_${i.toString().padLeft(2, '0')}',
        sequence: i,
        titleKey: 't$i',
        regionKey: 'r$i',
        regionTheme: 'theme',
        prerequisiteChapterIds: i == 1
            ? const []
            : ['chapter_${(i - 1).toString().padLeft(2, '0')}'],
        skillIds: const ['S'],
        lessonIds: [
          for (var l = 1; l <= 2; l++)
            'lesson_${i.toString().padLeft(2, '0')}_${l.toString().padLeft(2, '0')}',
        ],
        assessmentId: 'a$i',
        playable: true,
        contentVersion: '1',
      ),
  ];

  StudentProfile profile({int coins = 0, int xp = 0}) => StudentProfile(
        id: 's1',
        nickname: 'Test',
        avatarIndex: 0,
        preferredLanguage: 'en',
        createdAt: DateTime(2026),
        lastActiveAt: DateTime(2026),
        totalCoins: coins,
        totalXp: xp,
      );

  test('empty progress unlocks nothing except locked crystal', () {
    final statuses = evaluator.evaluate(
      profile: profile(),
      chapters: chapters,
      lessons: const [],
      skills: const [],
      rewards: const [],
    );
    expect(statuses.every((s) => !s.unlocked), isTrue);
  });

  test('first lesson and chapter clear unlock from completed rows', () {
    final lessons = [
      LessonProgress(
        studentId: 's1',
        lessonId: 'lesson_01_01',
        completed: true,
        bestStars: 3,
        completedAt: DateTime(2026),
      ),
      LessonProgress(
        studentId: 's1',
        lessonId: 'lesson_01_02',
        completed: true,
        bestStars: 2,
        completedAt: DateTime(2026),
      ),
    ];
    final statuses = evaluator.evaluate(
      profile: profile(coins: 120, xp: 250),
      chapters: chapters,
      lessons: lessons,
      skills: const [],
      rewards: const [],
    );
    bool unlocked(String id) =>
        statuses.firstWhere((s) => s.def.id == id).unlocked;
    expect(unlocked('first_lesson'), isTrue);
    expect(unlocked('perfect_lesson'), isTrue);
    expect(unlocked('chapter_01_clear'), isTrue);
    expect(unlocked('guardian_ch01'), isTrue);
    expect(unlocked('coins_100'), isTrue);
    expect(unlocked('xp_200'), isTrue);
    expect(unlocked('crystal_restored'), isFalse);
  });

  test('crystal award builder is idempotent when already awarded', () {
    expect(
      evaluator.buildCrystalAward(
        studentId: 's1',
        allChaptersDone: true,
        alreadyAwarded: true,
      ),
      isNull,
    );
    final tx = evaluator.buildCrystalAward(
      studentId: 's1',
      allChaptersDone: true,
      alreadyAwarded: false,
    );
    expect(tx, isNotNull);
    expect(tx!.rewardType, 'badge');
    expect(tx.sourceId, AchievementEvaluator.crystalAwardSourceId);
    expect(tx.id, AchievementEvaluator.crystalRewardId('s1'));
  });

  test('crystal unlocks from ledger even if chapter list incomplete in eval',
      () {
    final statuses = evaluator.evaluate(
      profile: profile(),
      chapters: chapters,
      lessons: const [],
      skills: const [],
      rewards: [
        RewardTransaction(
          id: AchievementEvaluator.crystalRewardId('s1'),
          studentId: 's1',
          rewardType: 'badge',
          amount: 1,
          reason: AchievementEvaluator.crystalAwardReason,
          sourceId: AchievementEvaluator.crystalAwardSourceId,
          createdAt: DateTime(2026),
        ),
      ],
    );
    expect(
      statuses.firstWhere((s) => s.def.id == 'crystal_restored').unlocked,
      isTrue,
    );
  });

  test('streak achievement uses consecutiveCorrect', () {
    final statuses = evaluator.evaluate(
      profile: profile(),
      chapters: chapters,
      lessons: const [],
      skills: [
        const SkillProgress(
          studentId: 's1',
          skillId: 'S',
          consecutiveCorrect: 5,
          attemptCount: 5,
          masteryScore: 40,
        ),
      ],
      rewards: const [],
    );
    expect(
      statuses.firstWhere((s) => s.def.id == 'streak_5').unlocked,
      isTrue,
    );
  });
}
