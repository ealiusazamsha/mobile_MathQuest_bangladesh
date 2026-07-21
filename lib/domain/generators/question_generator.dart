import '../entities/generated_question.dart';

/// Deterministic question generator (SRS 13). Same difficulty + seed must
/// always produce the identical question.
abstract class QuestionGenerator {
  String get id;
  String get skillId;
  String get questionType;

  GeneratedQuestion generate({required int difficulty, required int seed});
}

/// Registry of all available generators.
class GeneratorRegistry {
  GeneratorRegistry(List<QuestionGenerator> generators)
      : _byId = {for (final g in generators) g.id: g};

  final Map<String, QuestionGenerator> _byId;

  QuestionGenerator? byId(String id) => _byId[id];
  List<String> get ids => _byId.keys.toList();
}

/// English and Bangla names for the decimal places used in Class Four.
class PlaceNames {
  static const en = ['ones', 'tens', 'hundreds', 'thousands', 'ten thousands'];
  static const bn = ['একক', 'দশক', 'শতক', 'হাজার', 'অযুত'];
}
