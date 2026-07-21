import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/number_words.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.READ_WRITE: connect digits and number words in both directions
/// (SRS 11.1: read large numbers, write in words / in digits).
///
/// Choice labels are language-dependent (localizedChoices); the canonical
/// submitted value is always the number in international digits.
class NumberWordsGenerator implements QuestionGenerator {
  const NumberWordsGenerator();

  @override
  String get id => 'NUM.READ_WRITE';
  @override
  String get skillId => 'NUM.READ_WRITE';
  @override
  String get questionType => 'choose_answer';

  static const _ranges = {1: (100, 999), 2: (1000, 9999), 3: (10000, 99999)};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 61 + level);
    final (min, max) = _ranges[level]!;
    final n = rng.nextInt(min, max);

    // Distractors: plausible misreadings, kept inside the range and distinct.
    final candidates = <int>{
      _swapAdjacentDigits(n, rng),
      n + 100 <= max ? n + 100 : n - 100,
      _zeroConfusion(n),
      n + 10 <= max ? n + 10 : n - 10,
    }..removeWhere((d) => d == n || d < min || d > max);
    final values = [n, ...candidates.take(3)];
    final shuffled = rng.shuffled(values);

    final toWords = rng.nextBool(); // digits shown, words chosen — or reverse
    final nStr = n.toString();
    final nBn = BanglaDigits.toBangla(nStr);

    final localizedChoices = [
      for (final v in shuffled)
        toWords
            ? LocalizedText(
                en: NumberWords.english(v), bn: NumberWords.bangla(v))
            : LocalizedText(
                en: v.toString(), bn: BanglaDigits.toBangla(v.toString())),
    ];

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: toWords
          ? LocalizedText(
              en: 'How do you read $nStr in words?',
              bn: '$nBn সংখ্যাটি কথায় কীভাবে লেখা হয়?')
          : LocalizedText(
              en: 'Which number is "${NumberWords.english(n)}"?',
              bn: '"${NumberWords.bangla(n)}" কোন সংখ্যাটি?'),
      correctAnswer: nStr,
      choices: shuffled.map((v) => v.toString()).toList(),
      hints: [
        const LocalizedText(
            en: 'Break the number into thousands, hundreds, tens and ones.',
            bn: 'সংখ্যাটিকে হাজার, শতক, দশক ও এককে ভাগ করো।'),
        LocalizedText(
            en: 'The thousands part is ${n ~/ 1000 > 0 ? n ~/ 1000 : 'absent'}.',
            bn: 'হাজারের অংশটি ${n ~/ 1000 > 0 ? BanglaDigits.toBangla((n ~/ 1000).toString()) : 'নেই'}।'),
        const LocalizedText(
            en: 'Read each part from left to right and join them.',
            bn: 'প্রতিটি অংশ বাম থেকে ডানে পড়ে জুড়ে দাও।'),
      ],
      explanation: LocalizedText(
        en: '$nStr is read as "${NumberWords.english(n)}".',
        bn: '$nBn সংখ্যাটি কথায় "${NumberWords.bangla(n)}"।',
      ),
      presentation: {
        'number': nStr,
        'toWords': toWords,
        'choiceValues': shuffled.map((v) => v.toString()).toList(),
      },
      localizedChoices: localizedChoices,
    );
  }

  int _swapAdjacentDigits(int n, SeededRandom rng) {
    final digits = n.toString().split('');
    if (digits.length < 2) return n;
    final i = rng.nextInt(0, digits.length - 2);
    final swapped = List<String>.of(digits);
    final tmp = swapped[i];
    swapped[i] = swapped[i + 1];
    swapped[i + 1] = tmp;
    if (swapped[0] == '0') return n; // would change digit count
    return int.parse(swapped.join());
  }

  /// A misreading that drops or adds an internal zero-place, e.g. 4507
  /// misread as 457 * 10 + 7 patterns. Falls back to n±1 when not useful.
  int _zeroConfusion(int n) {
    final s = n.toString();
    if (s.contains('0')) {
      final without = s.replaceFirst('0', '');
      final v = int.tryParse(without) ?? n;
      // Keep the same digit count by appending a zero at the end.
      final padded = int.parse('${without}0');
      return padded.toString().length == s.length ? padded : v;
    }
    return n + 1;
  }
}
