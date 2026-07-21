import '../entities/chapter.dart';
import '../entities/lesson_progress.dart';
import '../entities/reward_transaction.dart';
import '../entities/skill_progress.dart';
import '../entities/student_profile.dart';
import 'mastery_calculator.dart';

/// Catalog entry. Unlock rules are evaluated from existing persisted progress
/// only — this is not a second reward engine.
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    required this.iconName,
  });

  final String id;
  final String titleKey;
  final String bodyKey;

  /// Logical icon name mapped in the UI layer.
  final String iconName;
}

class AchievementStatus {
  const AchievementStatus({
    required this.def,
    required this.unlocked,
  });

  final AchievementDef def;
  final bool unlocked;
}

/// Derives achievement unlocks from profile + progress rows.
class AchievementEvaluator {
  const AchievementEvaluator({this.mastery = const MasteryCalculator()});

  final MasteryCalculator mastery;

  static const crystalAwardSourceId = 'award_crystal_restored';
  static const crystalAwardReason = 'final_game_complete';

  static final catalog = <AchievementDef>[
    const AchievementDef(
      id: 'first_lesson',
      titleKey: 'achievement.first_lesson.title',
      bodyKey: 'achievement.first_lesson.body',
      iconName: 'flag',
    ),
    const AchievementDef(
      id: 'lessons_10',
      titleKey: 'achievement.lessons_10.title',
      bodyKey: 'achievement.lessons_10.body',
      iconName: 'school',
    ),
    const AchievementDef(
      id: 'lessons_50',
      titleKey: 'achievement.lessons_50.title',
      bodyKey: 'achievement.lessons_50.body',
      iconName: 'school',
    ),
    const AchievementDef(
      id: 'perfect_lesson',
      titleKey: 'achievement.perfect_lesson.title',
      bodyKey: 'achievement.perfect_lesson.body',
      iconName: 'star',
    ),
    const AchievementDef(
      id: 'stars_30',
      titleKey: 'achievement.stars_30.title',
      bodyKey: 'achievement.stars_30.body',
      iconName: 'star',
    ),
    const AchievementDef(
      id: 'stars_100',
      titleKey: 'achievement.stars_100.title',
      bodyKey: 'achievement.stars_100.body',
      iconName: 'star',
    ),
    const AchievementDef(
      id: 'guardians_3',
      titleKey: 'achievement.guardians_3.title',
      bodyKey: 'achievement.guardians_3.body',
      iconName: 'shield',
    ),
    const AchievementDef(
      id: 'all_guardians',
      titleKey: 'achievement.all_guardians.title',
      bodyKey: 'achievement.all_guardians.body',
      iconName: 'shield',
    ),
    const AchievementDef(
      id: 'skill_mastered_1',
      titleKey: 'achievement.skill_mastered_1.title',
      bodyKey: 'achievement.skill_mastered_1.body',
      iconName: 'bolt',
    ),
    const AchievementDef(
      id: 'skills_mastered_5',
      titleKey: 'achievement.skills_mastered_5.title',
      bodyKey: 'achievement.skills_mastered_5.body',
      iconName: 'bolt',
    ),
    const AchievementDef(
      id: 'coins_100',
      titleKey: 'achievement.coins_100.title',
      bodyKey: 'achievement.coins_100.body',
      iconName: 'coin',
    ),
    const AchievementDef(
      id: 'coins_500',
      titleKey: 'achievement.coins_500.title',
      bodyKey: 'achievement.coins_500.body',
      iconName: 'coin',
    ),
    const AchievementDef(
      id: 'xp_200',
      titleKey: 'achievement.xp_200.title',
      bodyKey: 'achievement.xp_200.body',
      iconName: 'xp',
    ),
    const AchievementDef(
      id: 'xp_1000',
      titleKey: 'achievement.xp_1000.title',
      bodyKey: 'achievement.xp_1000.body',
      iconName: 'xp',
    ),
    const AchievementDef(
      id: 'streak_5',
      titleKey: 'achievement.streak_5.title',
      bodyKey: 'achievement.streak_5.body',
      iconName: 'streak',
    ),
    const AchievementDef(
      id: 'crystal_restored',
      titleKey: 'achievement.crystal_restored.title',
      bodyKey: 'achievement.crystal_restored.body',
      iconName: 'crystal',
    ),
    // Chapter clears 1–14 (titles use {n} args in i18n).
    ...List.generate(
      14,
      (i) {
        final n = (i + 1).toString().padLeft(2, '0');
        return AchievementDef(
          id: 'chapter_${n}_clear',
          titleKey: 'achievement.chapter_clear.title',
          bodyKey: 'achievement.chapter_clear.body',
          iconName: 'chapter',
        );
      },
    ),
    // Guardian victories 1–14
    ...List.generate(
      14,
      (i) {
        final n = (i + 1).toString().padLeft(2, '0');
        return AchievementDef(
          id: 'guardian_ch$n',
          titleKey: 'achievement.guardian_win.title',
          bodyKey: 'achievement.guardian_win.body',
          iconName: 'shield',
        );
      },
    ),
  ];

  /// Stable id used for the one-time final-game badge ledger row.
  static String crystalRewardId(String studentId) =>
      '${studentId}_badge_crystal_restored';

  List<AchievementStatus> evaluate({
    required StudentProfile profile,
    required List<Chapter> chapters,
    required List<LessonProgress> lessons,
    required List<SkillProgress> skills,
    required List<RewardTransaction> rewards,
  }) {
    final completed =
        lessons.where((l) => l.completed).map((l) => l.lessonId).toSet();
    final completedCount = completed.length;
    final totalStars = lessons.fold<int>(0, (s, l) => s + l.bestStars);
    final hasPerfect = lessons.any((l) => l.bestStars >= 3);
    final masteredCount = skills
        .where((s) =>
            mastery.classify(s.masteryScore, s.attemptCount) ==
            MasteryStatus.mastered)
        .length;
    final streak5 = skills.any((s) => s.consecutiveCorrect >= 5);
    final guardianIds = {
      for (final c in chapters)
        if (c.lessonIds.isNotEmpty) c.lessonIds.last,
    };
    final guardiansDone = guardianIds.where(completed.contains).length;
    final allChaptersDone = chapters.isNotEmpty &&
        chapters.every((c) =>
            c.lessonIds.isNotEmpty && c.lessonIds.every(completed.contains));
    final crystalLedger = rewards.any((r) =>
        r.sourceId == crystalAwardSourceId ||
        r.id == crystalRewardId(profile.id));

    bool chapterClear(int n) {
      final id = 'chapter_${n.toString().padLeft(2, '0')}';
      final matches = chapters.where((c) => c.id == id);
      if (matches.isEmpty) return false;
      final c = matches.first;
      return c.lessonIds.isNotEmpty && c.lessonIds.every(completed.contains);
    }

    bool guardianClear(int n) {
      final id = 'chapter_${n.toString().padLeft(2, '0')}';
      final matches = chapters.where((c) => c.id == id);
      if (matches.isEmpty) return false;
      final c = matches.first;
      if (c.lessonIds.isEmpty) return false;
      return completed.contains(c.lessonIds.last);
    }

    bool unlockedFor(AchievementDef def) {
      switch (def.id) {
        case 'first_lesson':
          return completedCount >= 1;
        case 'lessons_10':
          return completedCount >= 10;
        case 'lessons_50':
          return completedCount >= 50;
        case 'perfect_lesson':
          return hasPerfect;
        case 'stars_30':
          return totalStars >= 30;
        case 'stars_100':
          return totalStars >= 100;
        case 'guardians_3':
          return guardiansDone >= 3;
        case 'all_guardians':
          return guardiansDone >= 14;
        case 'skill_mastered_1':
          return masteredCount >= 1;
        case 'skills_mastered_5':
          return masteredCount >= 5;
        case 'coins_100':
          return profile.totalCoins >= 100;
        case 'coins_500':
          return profile.totalCoins >= 500;
        case 'xp_200':
          return profile.totalXp >= 200;
        case 'xp_1000':
          return profile.totalXp >= 1000;
        case 'streak_5':
          return streak5;
        case 'crystal_restored':
          return allChaptersDone || crystalLedger;
        default:
          if (def.id.startsWith('chapter_') && def.id.endsWith('_clear')) {
            final n = int.tryParse(def.id.substring(8, 10));
            return n != null && chapterClear(n);
          }
          if (def.id.startsWith('guardian_ch')) {
            final n = int.tryParse(def.id.substring(11));
            return n != null && guardianClear(n);
          }
          return false;
      }
    }

    return [
      for (final def in catalog)
        AchievementStatus(def: def, unlocked: unlockedFor(def)),
    ];
  }

  /// Returns a badge transaction if the final award should be recorded.
  /// Caller must insert only when [alreadyAwarded] is false.
  RewardTransaction? buildCrystalAward({
    required String studentId,
    required bool allChaptersDone,
    required bool alreadyAwarded,
    DateTime? now,
  }) {
    if (!allChaptersDone || alreadyAwarded) return null;
    final at = now ?? DateTime.now();
    return RewardTransaction(
      id: crystalRewardId(studentId),
      studentId: studentId,
      rewardType: 'badge',
      amount: 1,
      reason: crystalAwardReason,
      sourceId: crystalAwardSourceId,
      createdAt: at,
    );
  }
}
