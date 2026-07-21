import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.PLACE_VALUE: rebuild a number by dragging its digits into a
/// place-value chart (SRS 11.1, 13.2).
///
/// Difficulty 1: 3-digit numbers, 2: 4-digit, 3: 5-digit.
class PlaceValueGenerator implements QuestionGenerator {
  const PlaceValueGenerator();

  @override
  String get id => 'NUM.PLACE_VALUE';
  @override
  String get skillId => 'NUM.PLACE_VALUE';
  @override
  String get questionType => 'drag_place_value';

  static const _ranges = {1: (100, 999), 2: (1000, 9999), 3: (10000, 99999)};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 31 + level);
    final (min, max) = _ranges[level]!;
    final number = rng.nextInt(min, max);
    final numberStr = number.toString();
    final digits = numberStr.split('');
    final shuffledDigits = rng.shuffled(digits);
    final digitCount = digits.length;

    // Highlighted digit for hint/explanation purposes.
    final targetIndex = rng.nextInt(0, digitCount - 1); // index from left
    final placeFromRight = digitCount - 1 - targetIndex;
    final targetDigit = digits[targetIndex];
    final placeEn = PlaceNames.en[placeFromRight];
    final placeBn = PlaceNames.bn[placeFromRight];
    final placeValue = int.parse(targetDigit) * _pow10(placeFromRight);

    final numberBn = BanglaDigits.toBangla(numberStr);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Rebuild the number $numberStr by dragging each digit to its place.',
        bn: 'প্রতিটি অঙ্ককে তার স্থানে টেনে এনে $numberBn সংখ্যাটি আবার গড়ে তোলো।',
      ),
      correctAnswer: numberStr,
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Start from the right: the last digit goes in the ones place.',
          bn: 'ডান দিক থেকে শুরু করো: শেষ অঙ্কটি এককের ঘরে বসে।',
        ),
        const LocalizedText(
          en: 'The places from right to left are: ones, tens, hundreds, thousands, ten thousands.',
          bn: 'ডান থেকে বামে স্থানগুলো হলো: একক, দশক, শতক, হাজার, অযুত।',
        ),
        LocalizedText(
          en: 'The digit $targetDigit belongs in the $placeEn place.',
          bn: '${BanglaDigits.toBangla(targetDigit)} অঙ্কটি $placeBn-এর ঘরে বসবে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'In $numberStr, the digit $targetDigit is in the $placeEn place, so its value is $placeValue. Reading right to left, each place is 10 times bigger.',
        bn: '$numberBn সংখ্যায় ${BanglaDigits.toBangla(targetDigit)} অঙ্কটি $placeBn-এর স্থানে আছে, তাই এর মান ${BanglaDigits.toBangla(placeValue.toString())}। ডান থেকে বামে প্রতিটি স্থান ১০ গুণ বড়।',
      ),
      presentation: {
        'number': numberStr,
        'digits': shuffledDigits,
        'placeCount': digitCount,
        'targetDigit': targetDigit,
        'targetPlaceFromRight': placeFromRight,
      },
    );
  }

  int _pow10(int e) {
    var v = 1;
    for (var i = 0; i < e; i++) {
      v *= 10;
    }
    return v;
  }
}
