import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database (SRS 27). Owns schema and migrations.
/// All student data stays on-device (SRS 30).
class AppDatabase {
  AppDatabase._(this.db, {this.recoveredFromCorruption = false});

  final Database db;

  /// True when the previous database file could not be opened and was kept
  /// as a `.corrupt-<timestamp>` backup while a fresh database was created.
  /// The UI surfaces this so data loss is never silent (SRS 31).
  final bool recoveredFromCorruption;

  static const _version = 2;

  static Future<AppDatabase> open({String? overridePath}) async {
    final path =
        overridePath ?? p.join(await getDatabasesPath(), 'mathquest.db');
    try {
      final db = await _openAt(path);
      // Cheap integrity probe: fails fast on a corrupted file.
      await db.rawQuery('SELECT count(*) FROM student_profiles LIMIT 1');
      return AppDatabase._(db);
    } on DatabaseException {
      // Preserve the corrupted file for possible recovery, then recreate.
      final backup = '$path.corrupt-${DateTime.now().millisecondsSinceEpoch}';
      try {
        await databaseFactory.deleteDatabase(backup);
        final file = File(path);
        if (file.existsSync()) {
          file.renameSync(backup);
        }
      } catch (_) {
        // If even renaming fails, fall through and let openDatabase throw.
      }
      final db = await _openAt(path);
      return AppDatabase._(db, recoveredFromCorruption: true);
    }
  }

  static Future<Database> _openAt(String path) => openDatabase(
        path,
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createAll,
        onUpgrade: _migrate,
      );

  static Future<void> _createAll(Database db, int version) async {
    await _createV1(db);
    if (version >= 2) await _createV2(db);
  }

  static Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE student_profiles (
        id TEXT PRIMARY KEY,
        nickname TEXT NOT NULL,
        avatar_index INTEGER NOT NULL DEFAULT 0,
        preferred_language TEXT NOT NULL DEFAULT 'bn',
        created_at INTEGER NOT NULL,
        last_active_at INTEGER NOT NULL,
        current_chapter_id TEXT NOT NULL DEFAULT 'chapter_01',
        total_coins INTEGER NOT NULL DEFAULT 0,
        total_xp INTEGER NOT NULL DEFAULT 0,
        use_bangla_digits INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE skill_progress (
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        skill_id TEXT NOT NULL,
        attempt_count INTEGER NOT NULL DEFAULT 0,
        correct_count INTEGER NOT NULL DEFAULT 0,
        first_attempt_correct_count INTEGER NOT NULL DEFAULT 0,
        hint_count INTEGER NOT NULL DEFAULT 0,
        average_response_time_ms INTEGER NOT NULL DEFAULT 0,
        consecutive_correct INTEGER NOT NULL DEFAULT 0,
        consecutive_incorrect INTEGER NOT NULL DEFAULT 0,
        mastery_score INTEGER NOT NULL DEFAULT 0,
        difficulty_level INTEGER NOT NULL DEFAULT 1,
        last_practised_at INTEGER,
        PRIMARY KEY (student_id, skill_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE lesson_progress (
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        lesson_id TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        best_stars INTEGER NOT NULL DEFAULT 0,
        best_score INTEGER NOT NULL DEFAULT 0,
        attempt_count INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER,
        PRIMARY KEY (student_id, lesson_id)
      )
    ''');
    await db.execute('''
      CREATE TABLE question_attempts (
        id TEXT PRIMARY KEY,
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        lesson_id TEXT NOT NULL,
        skill_id TEXT NOT NULL,
        difficulty INTEGER NOT NULL,
        question_seed INTEGER NOT NULL,
        generator_id TEXT NOT NULL,
        submitted_answer TEXT NOT NULL,
        correct_answer TEXT NOT NULL,
        is_correct INTEGER NOT NULL,
        hint_count INTEGER NOT NULL,
        response_time_ms INTEGER NOT NULL,
        attempted_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE reward_transactions (
        id TEXT PRIMARY KEY,
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        reward_type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        reason TEXT NOT NULL,
        source_id TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db
        .execute('CREATE INDEX idx_attempts_student_skill ON question_attempts '
            '(student_id, skill_id, attempted_at)');
    await db.execute('CREATE INDEX idx_rewards_student ON reward_transactions '
        '(student_id, created_at)');
  }

  static Future<void> _createV2(Database db) async {
    await db.execute('''
      CREATE TABLE section_timing_sessions (
        id TEXT PRIMARY KEY,
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        chapter_id TEXT NOT NULL,
        lesson_id TEXT NOT NULL,
        section_id TEXT NOT NULL,
        attempt_id TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        completed_at INTEGER,
        target_seconds INTEGER NOT NULL,
        active_elapsed_seconds INTEGER NOT NULL DEFAULT 0,
        paused_seconds INTEGER NOT NULL DEFAULT 0,
        overtime_seconds INTEGER NOT NULL DEFAULT 0,
        completion_result TEXT NOT NULL DEFAULT 'pending',
        accuracy REAL NOT NULL DEFAULT 0,
        hints_used INTEGER NOT NULL DEFAULT 0,
        language TEXT NOT NULL DEFAULT 'en',
        device_session_id TEXT
      )
    ''');
    await db
        .execute('CREATE INDEX idx_timing_student ON section_timing_sessions '
            '(student_id, started_at)');
    await db.execute(
        'CREATE UNIQUE INDEX idx_timing_attempt ON section_timing_sessions '
        '(student_id, section_id, attempt_id)');
    await db.execute('''
      CREATE TABLE story_progress (
        student_id TEXT NOT NULL REFERENCES student_profiles(id)
          ON DELETE CASCADE,
        segment_id TEXT NOT NULL,
        chapter_id TEXT NOT NULL,
        heard INTEGER NOT NULL DEFAULT 0,
        skipped INTEGER NOT NULL DEFAULT 0,
        heard_at INTEGER,
        PRIMARY KEY (student_id, segment_id)
      )
    ''');
  }

  static Future<void> _migrate(
      Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2 && newVersion >= 2) {
      await _createV2(db);
    }
  }

  Future<void> close() => db.close();
}
