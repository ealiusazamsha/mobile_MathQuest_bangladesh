import '../entities/student_profile.dart';

abstract class ProfileRepository {
  Future<List<StudentProfile>> getAll();
  Future<StudentProfile?> getById(String id);
  Future<void> create(StudentProfile profile);
  Future<void> update(StudentProfile profile);
  Future<void> delete(String id);
}
