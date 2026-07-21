import '../entities/chapter.dart';
import '../entities/lesson.dart';

abstract class CurriculumRepository {
  Future<List<Chapter>> loadChapters();
  Future<List<Lesson>> loadLessons(String chapterId);
}
