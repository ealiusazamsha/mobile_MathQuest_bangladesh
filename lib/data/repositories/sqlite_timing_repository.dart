import 'package:sqflite/sqflite.dart';

import '../../domain/entities/section_timing_session.dart';

class SqliteTimingRepository {
  SqliteTimingRepository(this._db);

  final Database _db;

  Future<void> upsert(SectionTimingSession s) async {
    await _db.insert(
      'section_timing_sessions',
      {
        'id': s.id,
        'student_id': s.studentId,
        'chapter_id': s.chapterId,
        'lesson_id': s.lessonId,
        'section_id': s.sectionId,
        'attempt_id': s.attemptId,
        'started_at': s.startedAt.millisecondsSinceEpoch,
        'completed_at': s.completedAt?.millisecondsSinceEpoch,
        'target_seconds': s.targetSeconds,
        'active_elapsed_seconds': s.activeElapsedSeconds,
        'paused_seconds': s.pausedSeconds,
        'overtime_seconds': s.overtimeSeconds,
        'completion_result': s.completionResult,
        'accuracy': s.accuracy,
        'hints_used': s.hintsUsed,
        'language': s.language,
        'device_session_id': s.deviceSessionId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<SectionTimingSession?> getById(String id) async {
    final rows = await _db.query('section_timing_sessions',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<SectionTimingSession?> getOpenAttempt({
    required String studentId,
    required String sectionId,
    required String attemptId,
  }) async {
    final rows = await _db.query(
      'section_timing_sessions',
      where:
          'student_id = ? AND section_id = ? AND attempt_id = ? AND completion_result = ?',
      whereArgs: [studentId, sectionId, attemptId, 'pending'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<List<SectionTimingSession>> forStudent(String studentId) async {
    final rows = await _db.query(
      'section_timing_sessions',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'started_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<SectionTimingSession>> completedForStudent(
      String studentId) async {
    final rows = await _db.query(
      'section_timing_sessions',
      where: 'student_id = ? AND completion_result = ?',
      whereArgs: [studentId, 'completed'],
      orderBy: 'completed_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  SectionTimingSession _fromRow(Map<String, Object?> r) => SectionTimingSession(
        id: r['id']! as String,
        studentId: r['student_id']! as String,
        chapterId: r['chapter_id']! as String,
        lessonId: r['lesson_id']! as String,
        sectionId: r['section_id']! as String,
        attemptId: r['attempt_id']! as String,
        startedAt: DateTime.fromMillisecondsSinceEpoch(r['started_at']! as int),
        completedAt: r['completed_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(r['completed_at']! as int),
        targetSeconds: r['target_seconds']! as int,
        activeElapsedSeconds: r['active_elapsed_seconds']! as int,
        pausedSeconds: r['paused_seconds']! as int,
        overtimeSeconds: r['overtime_seconds']! as int,
        completionResult: r['completion_result']! as String,
        accuracy: (r['accuracy']! as num).toDouble(),
        hintsUsed: r['hints_used']! as int,
        language: r['language']! as String,
        deviceSessionId: r['device_session_id'] as String?,
      );
}

class SqliteStoryProgressRepository {
  SqliteStoryProgressRepository(this._db);

  final Database _db;

  Future<void> markHeard({
    required String studentId,
    required String segmentId,
    required String chapterId,
    required bool skipped,
  }) async {
    await _db.insert(
      'story_progress',
      {
        'student_id': studentId,
        'segment_id': segmentId,
        'chapter_id': chapterId,
        'heard': 1,
        'skipped': skipped ? 1 : 0,
        'heard_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<String>> heardSegments(String studentId) async {
    final rows = await _db.query(
      'story_progress',
      columns: ['segment_id'],
      where: 'student_id = ? AND heard = 1',
      whereArgs: [studentId],
    );
    return rows.map((r) => r['segment_id']! as String).toSet();
  }

  Future<bool> hasHeard(String studentId, String segmentId) async {
    final rows = await _db.query(
      'story_progress',
      where: 'student_id = ? AND segment_id = ? AND heard = 1',
      whereArgs: [studentId, segmentId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
