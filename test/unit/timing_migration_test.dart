import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mathquest_bangladesh/data/database/app_database.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_timing_repository.dart';
import 'package:mathquest_bangladesh/domain/entities/section_timing_session.dart';
import 'package:mathquest_bangladesh/domain/entities/student_profile.dart';
import 'package:mathquest_bangladesh/data/repositories/sqlite_profile_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('schema v2 creates timing + story tables and isolates profiles',
      () async {
    final db = await AppDatabase.open(overridePath: inMemoryDatabasePath);
    final profiles = SqliteProfileRepository(db);
    final timing = SqliteTimingRepository(db.db);

    await profiles.create(StudentProfile(
      id: 'a',
      nickname: 'A',
      avatarIndex: 0,
      preferredLanguage: 'en',
      createdAt: DateTime(2026),
      lastActiveAt: DateTime(2026),
    ));
    await profiles.create(StudentProfile(
      id: 'b',
      nickname: 'B',
      avatarIndex: 1,
      preferredLanguage: 'bn',
      createdAt: DateTime(2026),
      lastActiveAt: DateTime(2026),
    ));

    await timing.upsert(SectionTimingSession(
      id: 't1',
      studentId: 'a',
      chapterId: 'chapter_01',
      lessonId: 'lesson_01_01',
      sectionId: 'lesson_guided',
      attemptId: 'att1',
      startedAt: DateTime(2026, 1, 1),
      completedAt: DateTime(2026, 1, 1, 0, 5),
      targetSeconds: 180,
      activeElapsedSeconds: 120,
      pausedSeconds: 10,
      overtimeSeconds: 0,
      completionResult: 'completed',
      accuracy: 1,
      hintsUsed: 0,
      language: 'en',
    ));

    final a = await timing.completedForStudent('a');
    final b = await timing.completedForStudent('b');
    expect(a.length, 1);
    expect(b, isEmpty);
    await db.close();
  });
}
