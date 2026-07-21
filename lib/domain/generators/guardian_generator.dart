import '../entities/generated_question.dart';
import 'compare_numbers_generator.dart';
import 'expanded_form_generator.dart';
import 'face_value_generator.dart';
import 'number_sequence_generator.dart';
import 'number_words_generator.dart';
import 'ordering_generator.dart';
import 'place_value_generator.dart';
import 'predecessor_successor_generator.dart';
import 'question_generator.dart';

/// Chapter 1 guardian challenge (SRS 9, 36): a mixed mastery assessment that
/// rotates deterministically through every Chapter 1 skill. The returned
/// question keeps the inner generator's id + skillId, so mistake review and
/// skill progress work unchanged.
class GuardianGenerator implements QuestionGenerator {
  const GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    PlaceValueGenerator(),
    CompareNumbersGenerator(),
    ExpandedFormGenerator(),
    NumberSequenceGenerator(),
    FaceValueGenerator(),
    OrderingGenerator(),
    PredecessorSuccessorGenerator(),
    NumberWordsGenerator(),
  ];

  @override
  String get id => 'NUM.GUARDIAN';
  @override
  String get skillId => 'NUM.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final delegate = _delegates[seed % _delegates.length];
    return delegate.generate(difficulty: difficulty, seed: seed);
  }
}
