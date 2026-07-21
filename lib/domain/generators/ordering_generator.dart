import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.ORDER: arrange numbers in ascending or descending order (SRS 11.1).
/// Numbers share the same digit count so students must compare place by
/// place; at least one tricky near-pair is included.
class OrderingGenerator implements QuestionGenerator {
  const OrderingGenerator();

  @override
  String get id => 'NUM.ORDER';
  @override
  String get skillId => 'NUM.ORDER';
  @override
  String get questionType => 'order_numbers';

  static const _ranges = {1: (100, 999), 2: (1000, 9999), 3: (10000, 99999)};
  static const _count = 4;

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 53 + level);
    final (min, max) = _ranges[level]!;

    final numbers = <int>{};
    final first = rng.nextInt(min, max);
    numbers.add(first);
    // A tricky near neighbour.
    final near = first + rng.nextInt(1, 9) * (rng.nextBool() ? 1 : 10);
    if (near <= max) numbers.add(near);
    while (numbers.length < _count) {
      numbers.add(rng.nextInt(min, max));
    }
    final list = rng.shuffled(numbers.toList());
    final ascending = rng.nextBool();
    final sorted = List<int>.of(list)..sort();
    if (!ascending) {
      sorted.setAll(0, sorted.reversed.toList());
    }
    final answer = sorted.join(',');
    final smallestEn = ascending ? 'smallest' : 'largest';
    final smallestBn = ascending ? 'ছোট' : 'বড়';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: ascending
          ? const LocalizedText(
              en: 'Arrange the numbers from smallest to largest.',
              bn: 'সংখ্যাগুলো ছোট থেকে বড় ক্রমে সাজাও।')
          : const LocalizedText(
              en: 'Arrange the numbers from largest to smallest.',
              bn: 'সংখ্যাগুলো বড় থেকে ছোট ক্রমে সাজাও।'),
      correctAnswer: answer,
      choices: const [],
      hints: [
        LocalizedText(
            en: 'Start by finding the $smallestEn number.',
            bn: 'প্রথমে সবচেয়ে $smallestBn সংখ্যাটি খুঁজে বের করো।'),
        const LocalizedText(
            en: 'All the numbers have the same number of digits, so compare from the left.',
            bn: 'সব সংখ্যার অঙ্ক সংখ্যা সমান, তাই বাম দিক থেকে তুলনা করো।'),
        const LocalizedText(
            en: 'If the first digits match, compare the next place to the right.',
            bn: 'প্রথম অঙ্ক মিলে গেলে ডানের পরের স্থানটি তুলনা করো।'),
      ],
      explanation: LocalizedText(
        en: 'Comparing place by place gives the order: ${sorted.join(', ')}.',
        bn: 'স্থান ধরে ধরে তুলনা করলে ক্রমটি হয়: ${BanglaDigits.toBangla(sorted.join(', '))}।',
      ),
      presentation: {
        'numbers': list,
        'ascending': ascending,
      },
    );
  }
}
