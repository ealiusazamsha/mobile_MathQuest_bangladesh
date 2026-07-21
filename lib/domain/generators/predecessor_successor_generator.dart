import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.PRED_SUCC: the number just before or just after N (SRS 11.1).
/// Biased toward boundary numbers (…99, …00) where borrowing/carrying
/// across places trips students up.
class PredecessorSuccessorGenerator implements QuestionGenerator {
  const PredecessorSuccessorGenerator();

  @override
  String get id => 'NUM.PRED_SUCC';
  @override
  String get skillId => 'NUM.PRED_SUCC';
  @override
  String get questionType => 'numeric_entry';

  static const _ranges = {1: (101, 998), 2: (1001, 9998), 3: (10001, 99998)};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 59 + level);
    final (min, max) = _ranges[level]!;

    var n = rng.nextInt(min, max);
    // ~40% of cases: snap to a tricky boundary (…99 or …00).
    final mode = rng.nextInt(0, 4);
    if (mode == 0) {
      n = (n ~/ 100) * 100; // e.g. 4500
      if (n < min) n += 100;
    } else if (mode == 1) {
      n = (n ~/ 100) * 100 + 99; // e.g. 4599
      if (n > max) n -= 100;
    }
    final successor = rng.nextBool();
    final answer = successor ? n + 1 : n - 1;

    final nBn = BanglaDigits.toBangla(n.toString());
    final answerBn = BanglaDigits.toBangla(answer.toString());

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: successor
          ? LocalizedText(
              en: 'What number comes just after $n?',
              bn: '$nBn-এর ঠিক পরের সংখ্যাটি কত?')
          : LocalizedText(
              en: 'What number comes just before $n?',
              bn: '$nBn-এর ঠিক আগের সংখ্যাটি কত?'),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        successor
            ? const LocalizedText(
                en: 'The successor is one more.',
                bn: 'পরবর্তী সংখ্যা মানে এক বেশি।')
            : const LocalizedText(
                en: 'The predecessor is one less.',
                bn: 'পূর্ববর্তী সংখ্যা মানে এক কম।'),
        successor
            ? LocalizedText(en: 'Add 1 to $n.', bn: '$nBn-এর সাথে ১ যোগ করো।')
            : LocalizedText(
                en: 'Subtract 1 from $n.', bn: '$nBn থেকে ১ বিয়োগ করো।'),
        const LocalizedText(
            en: 'Watch the places: after 99 comes 100, before 100 comes 99.',
            bn: 'স্থানগুলো খেয়াল করো: ৯৯-এর পরে ১০০, ১০০-এর আগে ৯৯।'),
      ],
      explanation: successor
          ? LocalizedText(
              en: '$n + 1 = $answer, so $answer comes just after $n.',
              bn:
                  '$nBn + ১ = $answerBn, তাই $nBn-এর ঠিক পরের সংখ্যা $answerBn।')
          : LocalizedText(
              en: '$n - 1 = $answer, so $answer comes just before $n.',
              bn: '$nBn - ১ = $answerBn, তাই $nBn-এর ঠিক আগের সংখ্যা $answerBn।'),
      presentation: {
        'reference': n.toString(),
        'direction': successor ? 'after' : 'before',
      },
    );
  }
}
