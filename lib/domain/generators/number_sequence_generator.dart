import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.SEQUENCE: find the missing term of an arithmetic sequence
/// (SRS 11.1: complete number sequences).
///
/// Contract: the missing position is any index 1..4 (never the first term,
/// so the rule is always inferable from at least one leading pair). Index 4
/// (last term, ~24% of cases) is the standard "find the next term" form;
/// the explanation always references the term before the blank, which
/// exists for every allowed index.
class NumberSequenceGenerator implements QuestionGenerator {
  const NumberSequenceGenerator();

  @override
  String get id => 'NUM.SEQUENCE';
  @override
  String get skillId => 'NUM.SEQUENCE';
  @override
  String get questionType => 'complete_sequence';

  static const _config = {
    1: (10, 500, [1, 2, 5, 10]),
    2: (100, 5000, [5, 10, 25, 50, 100]),
    3: (1000, 90000, [10, 50, 100, 500, 1000]),
  };
  static const _termCount = 5;

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 43 + level);
    final (min, max, steps) = _config[level]!;
    final step = rng.pick(steps) * (rng.nextInt(0, 4) == 0 ? -1 : 1);
    // Keep all terms positive and within range.
    final span = step.abs() * (_termCount - 1);
    final startMin = step > 0 ? min : min + span;
    final startMax = step > 0 ? max - span : max;
    final start = rng.nextInt(startMin, startMax);

    final terms = List<int>.generate(_termCount, (i) => start + i * step);
    final missingIndex = rng.nextInt(1, _termCount - 1);
    final answer = terms[missingIndex];

    final display = [
      for (var i = 0; i < terms.length; i++)
        i == missingIndex ? '▢' : terms[i].toString()
    ];
    final displayEn = display.join(', ');
    final displayBn = BanglaDigits.toBangla(displayEn);
    final stepAbs = step.abs();
    final direction = step > 0 ? 'adding' : 'subtracting';
    final directionBn = step > 0 ? 'যোগ' : 'বিয়োগ';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Find the missing number:  $displayEn',
        bn: 'হারানো সংখ্যাটি খুঁজে বের করো:  $displayBn',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'How much does the sequence change between two neighbouring numbers?',
          bn: 'পাশাপাশি দুটি সংখ্যার মধ্যে কত পার্থক্য?',
        ),
        LocalizedText(
          en: 'The rule is $direction $stepAbs each time.',
          bn: 'নিয়মটি হলো প্রতিবার ${BanglaDigits.toBangla(stepAbs.toString())} $directionBn করা।',
        ),
        const LocalizedText(
          en: 'Take the number before the blank and apply the rule once.',
          bn: 'খালি ঘরের আগের সংখ্যাটি নিয়ে নিয়মটি একবার প্রয়োগ করো।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The sequence changes by $step each time, so the missing number is ${terms[missingIndex - 1]} + ($step) = $answer.',
        bn: 'ধারাটি প্রতিবার ${BanglaDigits.toBangla(step.toString())} করে বদলায়, তাই হারানো সংখ্যাটি ${BanglaDigits.toBangla(terms[missingIndex - 1].toString())} + (${BanglaDigits.toBangla(step.toString())}) = ${BanglaDigits.toBangla(answer.toString())}।',
      ),
      presentation: {
        'terms': terms,
        'missingIndex': missingIndex,
        'step': step,
      },
    );
  }
}
