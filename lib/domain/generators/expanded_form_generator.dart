import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.EXPANDED: pick the value-pieces that rebuild a number
/// (e.g. 4527 -> 4000 + 500 + 20 + 7) (SRS 11.1).
class ExpandedFormGenerator implements QuestionGenerator {
  const ExpandedFormGenerator();

  @override
  String get id => 'NUM.EXPANDED';
  @override
  String get skillId => 'NUM.EXPANDED';
  @override
  String get questionType => 'build_expanded_form';

  static const _ranges = {1: (100, 999), 2: (1000, 9999), 3: (10000, 99999)};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 41 + level);
    final (min, max) = _ranges[level]!;
    var number = rng.nextInt(min, max);
    // Avoid numbers that collapse to a single part (e.g. 4000).
    if (_parts(number).length < 2) number += rng.nextInt(11, 99);
    if (number > max) number = max - rng.nextInt(11, 99);

    final parts = _parts(number);
    // Distractor pieces: wrong magnitudes of real digits. Each candidate is
    // only accepted if it cannot create a second subset that also sums to
    // the number (SRS 13.1 rule 1: exactly one valid answer).
    final distractors = <int>[];
    for (final p in parts) {
      for (final candidate in [p * 10, p ~/ 10]) {
        if (candidate <= 0 ||
            parts.contains(candidate) ||
            distractors.contains(candidate)) {
          continue;
        }
        if (!_createsAmbiguity(parts, distractors, candidate, number)) {
          distractors.add(candidate);
        }
        if (distractors.length >= 3) break;
      }
      if (distractors.length >= 3) break;
    }
    final tiles = rng.shuffled([...parts, ...distractors]);
    final answer = (List<int>.of(parts)..sort()).join('+');
    final numberBn = BanglaDigits.toBangla(number.toString());
    final exampleEn = parts.join(' + ');
    final exampleBn = BanglaDigits.toBangla(exampleEn);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Select the pieces that add up to $number.',
        bn: 'যে খণ্ডগুলো যোগ করলে $numberBn হয় সেগুলো বেছে নাও।',
      ),
      correctAnswer: answer,
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Look at one digit at a time. What is the value of the first digit?',
          bn: 'একবারে একটি অঙ্ক দেখো। প্রথম অঙ্কটির মান কত?',
        ),
        const LocalizedText(
          en: 'A digit in the hundreds place is worth digit × 100.',
          bn: 'শতকের ঘরের একটি অঙ্কের মান হলো অঙ্ক × ১০০।',
        ),
        LocalizedText(
          en: 'You need exactly ${parts.length} pieces, one for each non-zero digit.',
          bn: 'তোমার ঠিক ${BanglaDigits.toBangla(parts.length.toString())}টি খণ্ড দরকার, প্রতিটি শূন্য নয় এমন অঙ্কের জন্য একটি।',
        ),
      ],
      explanation: LocalizedText(
        en: '$number = $exampleEn. Each non-zero digit contributes its digit times the value of its place.',
        bn: '$numberBn = $exampleBn। শূন্য নয় এমন প্রতিটি অঙ্ক তার স্থানের মান অনুযায়ী যোগ হয়।',
      ),
      presentation: {
        'number': number,
        'tiles': tiles,
        'partCount': parts.length,
      },
    );
  }

  /// True if adding [candidate] to the tile pool would allow a second,
  /// different subset of tiles to sum to [number].
  bool _createsAmbiguity(
      List<int> parts, List<int> existing, int candidate, int number) {
    final tiles = [...parts, ...existing, candidate];
    final n = tiles.length;
    final correct = {...parts};
    var matches = 0;
    for (var mask = 1; mask < (1 << n); mask++) {
      var sum = 0;
      final subset = <int>{};
      for (var i = 0; i < n; i++) {
        if (mask & (1 << i) != 0) {
          sum += tiles[i];
          subset.add(tiles[i]);
        }
      }
      if (sum == number) {
        if (subset.length != correct.length || !subset.containsAll(correct)) {
          return true;
        }
        matches++;
        if (matches > 1) return true;
      }
    }
    return false;
  }

  /// Non-zero place-value parts of [n], largest first.
  List<int> _parts(int n) {
    final digits = n.toString().split('');
    final parts = <int>[];
    for (var i = 0; i < digits.length; i++) {
      final d = int.parse(digits[i]);
      if (d == 0) continue;
      var value = d;
      for (var p = 0; p < digits.length - 1 - i; p++) {
        value *= 10;
      }
      parts.add(value);
    }
    return parts;
  }
}
