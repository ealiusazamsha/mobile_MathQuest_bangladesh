import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// NUM.COMPARE: choose <, > or = between two numbers (SRS 11.1).
class CompareNumbersGenerator implements QuestionGenerator {
  const CompareNumbersGenerator();

  @override
  String get id => 'NUM.COMPARE';
  @override
  String get skillId => 'NUM.COMPARE';
  @override
  String get questionType => 'choose_comparison';

  static const _ranges = {1: (100, 999), 2: (1000, 9999), 3: (10000, 99999)};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 37 + level);
    final (min, max) = _ranges[level]!;

    final a = rng.nextInt(min, max);
    int b;
    final mode = rng.nextInt(0, 9);
    if (mode == 0) {
      b = a; // occasionally equal
    } else if (mode <= 4) {
      // Tricky pair: same leading digits, differ in a lower place.
      final delta = rng.nextInt(1, 9) * (rng.nextBool() ? 1 : 10);
      b = (a + delta) <= max ? a + delta : a - delta;
    } else {
      b = rng.nextInt(min, max);
    }

    final answer = a < b ? '<' : (a > b ? '>' : '=');
    final aBn = BanglaDigits.toBangla(a.toString());
    final bBn = BanglaDigits.toBangla(b.toString());

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which sign makes this true?  $a ▢ $b',
        bn: 'কোন চিহ্নটি বসালে সঠিক হবে?  $aBn ▢ $bBn',
      ),
      correctAnswer: answer,
      choices: const ['<', '>', '='],
      hints: [
        const LocalizedText(
          en: 'First count the digits of both numbers.',
          bn: 'প্রথমে দুটি সংখ্যার অঙ্ক গুনে দেখো।',
        ),
        const LocalizedText(
          en: 'If the digit counts are equal, compare the digits from the left, one place at a time.',
          bn: 'অঙ্ক সংখ্যা সমান হলে বাম দিক থেকে এক এক স্থান করে অঙ্ক তুলনা করো।',
        ),
        const LocalizedText(
          en: 'The open side of < and > always faces the bigger number.',
          bn: '< এবং > চিহ্নের খোলা দিকটি সবসময় বড় সংখ্যার দিকে থাকে।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a $answer $b. Compare place by place from the left; the first different digit decides which number is bigger.',
        bn: '$aBn $answer $bBn। বাম দিক থেকে স্থান ধরে ধরে তুলনা করো; প্রথম যে অঙ্ক আলাদা, সেটিই ঠিক করে কোন সংখ্যা বড়।',
      ),
      presentation: {'a': a, 'b': b},
    );
  }
}
