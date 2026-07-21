import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/app/app.dart';
import 'package:mathquest_bangladesh/app/providers.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_profile_repository.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_progress_repository.dart';
import 'package:mathquest_bangladesh/domain/entities/lesson_progress.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Shared helpers for on-device integration tests.
///
/// Fixtures seed the real on-device database directly (completing a chapter
/// through the UI would need the clock-seeded answers), then verify the
/// production UI honours that persisted state. Uses the stable keys added
/// to the app: `region-<chapterId>`, `chapter-lesson-list`,
/// `chapter-locked-state`, and `activity-*` keys.
class TestEnv {
  TestEnv._(this.db, this.prefs);

  final AppDatabase db;
  final SharedPreferences prefs;

  SqliteProfileRepository get profiles => SqliteProfileRepository(db);
  SqliteProgressRepository get progress => SqliteProgressRepository(db);

  /// Wipes the on-device test database + prefs for a clean first-launch.
  static Future<TestEnv> fresh({
    String locale = 'en',
    bool reducedMotion = false,
  }) async {
    final path = p.join(await getDatabasesPath(), 'mathquest.db');
    await databaseFactory.deleteDatabase(path);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('locale', locale);
    await prefs.setBool('reducedMotion', reducedMotion);
    // Keep integration runs deterministic — narration is covered by dedicated suites.
    await prefs.setBool('autoPlayStories', false);
    await prefs.setBool('musicEnabled', false);
    final db = await AppDatabase.open();
    return TestEnv._(db, prefs);
  }

  /// Reopens the same on-device database file — restart simulation.
  static Future<TestEnv> relaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final db = await AppDatabase.open();
    return TestEnv._(db, prefs);
  }

  Future<StudentProfile> seedProfile(
    String id,
    String name, {
    int coins = 0,
    int xp = 0,
    String preferredLanguage = 'en',
  }) async {
    final profile = StudentProfile(
      id: id,
      nickname: name,
      avatarIndex: 0,
      preferredLanguage: preferredLanguage,
      createdAt: DateTime(2026),
      lastActiveAt: DateTime(2026),
      totalCoins: coins,
      totalXp: xp,
    );
    await profiles.create(profile);
    return profile;
  }

  Future<void> setReducedMotion(bool value) async {
    await prefs.setBool('reducedMotion', value);
  }

  Future<void> selectProfile(String id) =>
      prefs.setString('active_profile_id', id);

  Future<void> seedChapterComplete(String studentId, int chapter,
      {int lessons = 9}) async {
    for (var i = 1; i <= lessons; i++) {
      await progress.upsertLessonProgress(LessonProgress(
        studentId: studentId,
        lessonId: 'lesson_${chapter.toString().padLeft(2, '0')}'
            '_${i.toString().padLeft(2, '0')}',
        completed: true,
        bestStars: 2,
        completedAt: DateTime(2026),
      ));
    }
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MathQuestApp(),
    ));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    try {
      await db.close();
    } catch (_) {}
  }
}

/// Bounded real-time wait: pumps until [finder] matches or fails with a
/// tree summary. Never uses unbounded pumpAndSettle (splash spinner).
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 150,
  String? because,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  final types = tester.allWidgets.map((w) => w.runtimeType).toSet().take(40);
  fail('Timed out waiting for $finder'
      '${because == null ? '' : ' ($because)'}. Present: $types');
}

/// Asserts [finder] does NOT appear within a settling window.
Future<void> expectNever(WidgetTester tester, Finder finder,
    {int pumps = 20}) async {
  for (var i = 0; i < pumps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    expect(finder, findsNothing);
  }
}

/// Scrolls a world-map list until [finder] is built and visible.
Future<void> scrollUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxDrags = 24,
}) async {
  for (var i = 0; i < maxDrags; i++) {
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 200));
      return;
    }
    final scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isEmpty) break;
    await tester.drag(scrollable.first, const Offset(0, -280));
    await tester.pump(const Duration(milliseconds: 200));
  }
  await waitFor(tester, finder, because: 'scrollUntilFound exhausted');
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 200));
}
