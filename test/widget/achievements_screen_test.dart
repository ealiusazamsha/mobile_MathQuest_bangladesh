import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/app/localization/app_localizations.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/domain/entities/chapter.dart';
import 'package:mathquest_bangladesh/domain/entities/lesson_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/question_attempt.dart';
import 'package:mathquest_bangladesh/domain/entities/reward_transaction.dart';
import 'package:mathquest_bangladesh/domain/entities/skill_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:mathquest_bangladesh/domain/repositories/progress_repository.dart';
import 'package:mathquest_bangladesh/features/achievements/achievements_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProgress implements ProgressRepository {
  _FakeProgress(this.lessons);
  final List<LessonProgress> lessons;

  @override
  Future<List<LessonProgress>> getAllLessonProgress(String studentId) async =>
      lessons;

  @override
  Future<List<SkillProgress>> getAllSkillProgress(String studentId) async => [];

  @override
  Future<List<RewardTransaction>> getRewards(
          String studentId, int limit) async =>
      [];

  @override
  Future<void> insertAttempt(QuestionAttempt attempt) async {}
  @override
  Future<void> insertReward(RewardTransaction reward) async {}
  @override
  Future<LessonProgress?> getLessonProgress(
          String studentId, String lessonId) async =>
      null;
  @override
  Future<SkillProgress> getSkillProgress(
          String studentId, String skillId) async =>
      SkillProgress(studentId: studentId, skillId: skillId);
  @override
  Future<List<QuestionAttempt>> getRecentAttempts(
          String studentId, String skillId, int limit) async =>
      [];
  @override
  Future<List<QuestionAttempt>> getMistakes(
          String studentId, int limit) async =>
      [];
  @override
  Future<void> resetStudent(String studentId) async {}
  @override
  Future<void> upsertLessonProgress(LessonProgress progress) async {}
  @override
  Future<void> upsertSkillProgress(SkillProgress progress) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('achievements list shows locked and unlocked cards',
      (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final profile = StudentProfile(
      id: 'a1',
      nickname: 'Asha',
      avatarIndex: 0,
      preferredLanguage: 'en',
      createdAt: DateTime(2026),
      lastActiveAt: DateTime(2026),
      totalCoins: 150,
      totalXp: 0,
    );
    final lessons = [
      LessonProgress(
        studentId: 'a1',
        lessonId: 'lesson_01_01',
        completed: true,
        bestStars: 3,
        completedAt: DateTime(2026),
      ),
    ];
    const chapters = [
      Chapter(
        id: 'chapter_01',
        sequence: 1,
        titleKey: 'chapterTitle.chapter_01',
        regionKey: 'region.chapter_01',
        regionTheme: 'number_valley',
        prerequisiteChapterIds: [],
        skillIds: ['NUM.PLACE_VALUE'],
        lessonIds: ['lesson_01_01', 'lesson_01_02'],
        assessmentId: 'a1',
        playable: true,
        contentVersion: '1',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          activeProfileProvider.overrideWith((ref) {
            final n = ActiveProfileNotifier(ref);
            n.state = profile;
            return n;
          }),
          chaptersProvider.overrideWith((ref) async => chapters),
          progressRepositoryProvider.overrideWithValue(_FakeProgress(lessons)),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: AchievementsScreen(),
        ),
      ),
    );

    // Allow AppLocalizations.delegate + FutureBuilder to resolve.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const Key('achievements-list')).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('achievements-list')), findsOneWidget);
    expect(find.byKey(const Key('achievement-first_lesson')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('achievement-coins_100')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('achievement-coins_100')), findsOneWidget);
  });
}
