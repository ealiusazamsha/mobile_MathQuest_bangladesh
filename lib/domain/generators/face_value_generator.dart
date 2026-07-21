import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.FACE_VALUE: distinguish place value from face value (SRS 11.1).
///
/// Generated numbers have all-distinct digits so "the digit d" is
/// unambiguous. Asks either the place value or the face value of a chosen
/// digit; distractors are the other quantity and wrong magnitudes.
class FaceValueGenerator implements QuestionGenerator {
  const FaceValueGenerator();

  @override
  String get id => 'NUM.FACE_VALUE';
  @override
  String get skillId => 'NUM.FACE_VALUE';
  @override
  String get questionType => 'choose_answer';

  static const _digitCounts = {1: 3, 2: 4, 3: 5};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 47 + level);
    final digitCount = _digitCounts[level]!;

    // Build a number with distinct digits, first digit non-zero.
    final available = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
    final digits = <int>[];
    for (var i = 0; i < digitCount; i++) {
      while (true) {
        final d = rng.pick(available);
        if (i == 0 && d == 0) continue;
        digits.add(d);
        available.remove(d);
        break;
      }
    }
    final numberStr = digits.join();

    // Choose a non-zero digit to ask about.
    final nonZeroIndexes = [
      for (var i = 0; i < digits.length; i++)
        if (digits[i] != 0) i
    ];
    final targetIndex = rng.pick(nonZeroIndexes);
    final targetDigit = digits[targetIndex];
    final placeFromRight = digitCount - 1 - targetIndex;
    var placeValue = targetDigit;
    for (var i = 0; i < placeFromRight; i++) {
      placeValue *= 10;
    }
    final faceValue = targetDigit;
    final askPlace = rng.nextBool();
    final answer = askPlace ? placeValue : faceValue;

    // Distractors: the other quantity plus wrong magnitudes, all distinct
    // from the answer and from each other.
    final candidates = <int>[
      askPlace ? faceValue : placeValue,
      placeValue * 10,
      placeValue ~/ 10,
      faceValue * 10,
    ];
    final choices = <int>[answer];
    for (final c in candidates) {
      if (c > 0 && !choices.contains(c) && choices.length < 4) {
        choices.add(c);
      }
    }
    final shuffledChoices = rng.shuffled(choices);

    final numberBn = BanglaDigits.toBangla(numberStr);
    final digitBn = BanglaDigits.toBangla(targetDigit.toString());
    final placeEn = PlaceNames.en[placeFromRight];
    final placeBn = PlaceNames.bn[placeFromRight];

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: askPlace
          ? LocalizedText(
              en: 'In $numberStr, what is the place value of the digit $targetDigit?',
              bn: '$numberBn সংখ্যায় $digitBn অঙ্কটির স্থানীয় মান কত?',
            )
          : LocalizedText(
              en: 'In $numberStr, what is the face value of the digit $targetDigit?',
              bn: '$numberBn সংখ্যায় $digitBn অঙ্কটির স্বকীয় মান কত?',
            ),
      correctAnswer: answer.toString(),
      choices: shuffledChoices.map((c) => c.toString()).toList(),
      hints: [
        askPlace
            ? const LocalizedText(
                en: 'Find which place the digit sits in first.',
                bn: 'প্রথমে দেখো অঙ্কটি কোন স্থানে বসে আছে।')
            : const LocalizedText(
                en: 'The face value never depends on the position.',
                bn: 'স্বকীয় মান কখনো অবস্থানের উপর নির্ভর করে না।'),
        LocalizedText(
            en: 'The digit $targetDigit is in the $placeEn place.',
            bn: '$digitBn অঙ্কটি $placeBn-এর স্থানে আছে।'),
        askPlace
            ? const LocalizedText(
                en: 'Place value = digit × value of its place.',
                bn: 'স্থানীয় মান = অঙ্ক × তার স্থানের মান।')
            : LocalizedText(
                en: 'Face value is simply the digit itself: $targetDigit.',
                bn: 'স্বকীয় মান হলো অঙ্কটি নিজেই: $digitBn।'),
      ],
      explanation: LocalizedText(
        en: 'In $numberStr the digit $targetDigit sits in the $placeEn place. '
            'Its place value is $placeValue and its face value is $faceValue.',
        bn: '$numberBn সংখ্যায় $digitBn অঙ্কটি $placeBn-এর স্থানে আছে। এর স্থানীয় মান '
            '${BanglaDigits.toBangla(placeValue.toString())} এবং স্বকীয় মান $digitBn।',
      ),
      presentation: {
        'number': numberStr,
        'targetDigit': targetDigit,
        'askPlace': askPlace,
        'choiceValues': shuffledChoices.map((c) => c.toString()).toList(),
      },
    );
  }
}
