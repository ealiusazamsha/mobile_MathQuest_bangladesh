import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../database/app_database.dart';

class SqliteProfileRepository implements ProfileRepository {
  SqliteProfileRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<StudentProfile>> getAll() async {
    final rows =
        await _db.db.query('student_profiles', orderBy: 'created_at ASC');
    return rows.map(StudentProfile.fromMap).toList();
  }

  @override
  Future<StudentProfile?> getById(String id) async {
    final rows = await _db.db
        .query('student_profiles', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : StudentProfile.fromMap(rows.first);
  }

  @override
  Future<void> create(StudentProfile profile) async {
    // Sanitize nickname (SRS 31): strip control chars, cap length.
    final safe =
        profile.nickname.replaceAll(RegExp(r'[\x00-\x1F<>]'), '').trim();
    final sanitized = profile.copyWith(
        nickname: safe.isEmpty
            ? 'Explorer'
            : safe.substring(0, safe.length > 24 ? 24 : safe.length));
    await _db.db.insert('student_profiles', sanitized.toMap());
  }

  @override
  Future<void> update(StudentProfile profile) async {
    await _db.db.update('student_profiles', profile.toMap(),
        where: 'id = ?', whereArgs: [profile.id]);
  }

  @override
  Future<void> delete(String id) async {
    await _db.db.delete('student_profiles', where: 'id = ?', whereArgs: [id]);
  }
}
