import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:mathquest_bangladesh/data/repositories/asset_curriculum_repository.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_profile_repository.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_progress_repository.dart';
import 'package:mathquest_bangladesh/domain/entities/lesson_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:mathquest_bangladesh/features/world_map/chapter_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/widget_harness.dart';

/// Automated evidence for the prerequisite route guard: direct navigation to
/// a chapter route (`/chapter/<id>`) must respect the unlock chain from
/// persisted progress, per profile — not UI-icon state only.
///
/// Deterministic fixtures: no-isolate sqlite, File-backed curriculum loading
/// (no platform-channel asset IO), synchronous localization harness, and
/// stable state keys (`chapter-locked-state` / `chapter-lesson-list`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  databaseFactory = databaseFactoryFfiNoIsolate;

  final lockedState = find.byKey(const Key('chapter-locked-state'));
  final lessonList = find.byKey(const Key('chapter-lesson-list'));

  StudentProfile profile(String id, String name) => StudentProfile(
        id: id,
        nickname: name,
        avatarIndex: 0,
        preferredLanguage: 'en',
        createdAt: DateTime(2026),
        lastActiveAt: DateTime(2026),
      );

  Future<(AppDatabase, ProviderContainer)> setUpEnv() async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    final prefs = await SharedPreferences.getInstance();
    final db = await AppDatabase.open(overridePath: inMemoryDatabasePath);
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      // File-backed loader: curriculum futures complete on microtasks
      // instead of the real-time platform-channel event loop.
      curriculumRepositoryProvider.overrideWithValue(
        AssetCurriculumRepository(
          bundleLoader: (path) async => File(path).readAsStringSync(),
        ),
      ),
    ]);
    return (db, container);
  }

  Widget wrap(ProviderContainer container, Widget child) =>
      UncontrolledProviderScope(
        container: container,
        child: harnessApp(child),
      );

  Future<void> completeChapter(
      SqliteProgressRepository progress, String studentId, int chapter,
      {int lessons = 9}) async {
    for (var i = 1; i <= lessons; i++) {
      await progress.upsertLessonProgress(LessonProgress(
        studentId: studentId,
        lessonId:
            'lesson_${chapter.toString().padLeft(2, '0')}_${i.toString().padLeft(2, '0')}',
        completed: true,
        bestStars: 2,
        completedAt: DateTime(2026),
      ));
    }
  }

  testWidgets('chapter 1 is always accessible', (tester) async {
    final (db, container) = await setUpEnv();
    addTearDown(db.close);
    addTearDown(container.dispose);
    await SqliteProfileRepository(db).create(profile('sA', 'A'));
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sA', 'A'));

    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_01')));
    await pumpUntilFound(tester, lessonList);
    expect(lockedState, findsNothing);
  });

  testWidgets('chapter 2 is locked without the chapter 1 prerequisite',
      (tester) async {
    final (db, container) = await setUpEnv();
    addTearDown(db.close);
    addTearDown(container.dispose);
    await SqliteProfileRepository(db).create(profile('sA', 'A'));
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sA', 'A'));

    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_02')));
    await pumpUntilFound(tester, lockedState);
    expect(lessonList, findsNothing,
        reason: 'direct navigation must be denied by the production guard');
  });

  testWidgets('completing chapter 1 unlocks chapter 2 but NOT chapter 3',
      (tester) async {
    final (db, container) = await setUpEnv();
    addTearDown(db.close);
    addTearDown(container.dispose);
    await SqliteProfileRepository(db).create(profile('sA', 'A'));
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sA', 'A'));
    await completeChapter(SqliteProgressRepository(db), 'sA', 1);

    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_02')));
    await pumpUntilFound(tester, lessonList);

    await tester.pumpWidget(wrap(container, const SizedBox()));
    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_03')));
    await pumpUntilFound(tester, lockedState);
    expect(lessonList, findsNothing,
        reason: 'chapter 3 must stay locked until chapter 2 completes');
  });

  testWidgets('chapter 4 unlocks only after chapter 3', (tester) async {
    final (db, container) = await setUpEnv();
    addTearDown(db.close);
    addTearDown(container.dispose);
    final progress = SqliteProgressRepository(db);
    await SqliteProfileRepository(db).create(profile('sA', 'A'));
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sA', 'A'));
    await completeChapter(progress, 'sA', 1);
    await completeChapter(progress, 'sA', 2, lessons: 6);

    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_04')));
    await pumpUntilFound(tester, lockedState);

    await completeChapter(progress, 'sA', 3, lessons: 6);
    await tester.pumpWidget(wrap(container, const SizedBox()));
    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_04')));
    await pumpUntilFound(tester, lessonList);
  });

  testWidgets('profiles have independent chapter lock states', (tester) async {
    final (db, container) = await setUpEnv();
    addTearDown(db.close);
    addTearDown(container.dispose);
    final profiles = SqliteProfileRepository(db);
    await profiles.create(profile('sA', 'A'));
    await profiles.create(profile('sB', 'B'));
    await completeChapter(SqliteProgressRepository(db), 'sA', 1);

    // Profile A: unlocked.
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sA', 'A'));
    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_02')));
    await pumpUntilFound(tester, lessonList);

    // Profile B: still locked.
    await container
        .read(activeProfileProvider.notifier)
        .select(profile('sB', 'B'));
    await tester.pumpWidget(wrap(container, const SizedBox()));
    await tester.pumpWidget(
        wrap(container, const ChapterScreen(chapterId: 'chapter_02')));
    await pumpUntilFound(tester, lockedState);
    expect(lessonList, findsNothing,
        reason: 'profile B must not inherit profile A unlocks');
  });
}
