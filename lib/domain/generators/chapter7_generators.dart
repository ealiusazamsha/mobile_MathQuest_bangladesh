import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 7 — Multiples and Factors (Factor Forge, SRS 11.7).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

List<int> _factorsOf(int n) {
  final out = <int>[];
  for (var i = 1; i * i <= n; i++) {
    if (n % i == 0) {
      out.add(i);
      if (i != n ~/ i) out.add(n ~/ i);
    }
  }
  out.sort();
  return out;
}

/// FAC.MULTIPLES: identify a multiple of a number.
class FacMultiplesGenerator implements QuestionGenerator {
  const FacMultiplesGenerator();

  @override
  String get id => 'FAC.MULTIPLES';
  @override
  String get skillId => 'FAC.MULTIPLES';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 191 + level);
    final base = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 9 : 12));
    final k = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 10 : 15));
    final correct = base * k;

    final cleaned = <int>[];
    var probe = 1;
    while (cleaned.length < 3) {
      final n = correct + probe;
      probe++;
      if (n <= 0 || n == correct || n % base == 0) continue;
      if (!cleaned.contains(n)) cleaned.add(n);
    }
    final choices = rng.shuffled([correct, ...cleaned]);
    final values = choices.map((n) => n.toString()).toList();

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which number is a multiple of $base?',
        bn: 'কোন সংখ্যাটি ${_bn(base)}-এর গুণিতক?',
      ),
      correctAnswer: correct.toString(),
      choices: values,
      hints: [
        LocalizedText(
          en: 'Multiples of $base are $base, ${base * 2}, ${base * 3}, …',
          bn: '${_bn(base)}-এর গুণিতক: ${_bn(base)}, ${_bn(base * 2)}, '
              '${_bn(base * 3)}, …',
        ),
        LocalizedText(
          en: 'Check which choice divides evenly by $base.',
          bn: 'কোন পছন্দ ${_bn(base)} দিয়ে নিঃশেষে ভাগ যায় দেখো।',
        ),
        LocalizedText(
          en: '$correct ÷ $base = $k with no remainder.',
          bn: '${_bn(correct)} ÷ ${_bn(base)} = ${_bn(k)}, ভাগশেষ নেই।',
        ),
      ],
      explanation: LocalizedText(
        en: '$correct is a multiple of $base because $base × $k = $correct.',
        bn: '${_bn(correct)} হলো ${_bn(base)}-এর গুণিতক, কারণ ${_bn(base)} × '
            '${_bn(k)} = ${_bn(correct)}।',
      ),
      presentation: {
        'base': base,
        'multiple': correct,
        'k': k,
        'choiceValues': values,
      },
      localizedChoices: [
        for (final n in choices) LocalizedText(en: n.toString(), bn: _bn(n)),
      ],
    );
  }
}

/// FAC.FACTORS: identify a factor of a number.
class FacFactorsGenerator implements QuestionGenerator {
  const FacFactorsGenerator();

  @override
  String get id => 'FAC.FACTORS';
  @override
  String get skillId => 'FAC.FACTORS';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 193 + level);
    final n = switch (level) {
      1 => rng.nextInt(6, 24),
      2 => rng.nextInt(12, 48),
      _ => rng.nextInt(20, 72),
    };
    final factors = _factorsOf(n);
    // Prefer a non-trivial factor when available.
    final correct = factors.length > 2
        ? factors[rng.nextInt(1, factors.length - 2)]
        : factors[rng.nextInt(0, factors.length - 1)];

    final distractors = <int>[];
    var probe = 1;
    while (distractors.length < 3) {
      final d = correct + probe;
      probe++;
      if (d <= 0 || d == correct || n % d == 0) continue;
      if (!distractors.contains(d)) distractors.add(d);
    }
    final choices = rng.shuffled([correct, ...distractors]);
    final values = choices.map((e) => e.toString()).toList();

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which number is a factor of $n?',
        bn: 'কোন সংখ্যাটি ${_bn(n)}-এর উৎপাদক?',
      ),
      correctAnswer: correct.toString(),
      choices: values,
      hints: [
        LocalizedText(
          en: 'A factor of $n divides $n with no remainder.',
          bn: '${_bn(n)}-এর উৎপাদক ${_bn(n)}-কে নিঃশেষে ভাগ করে।',
        ),
        LocalizedText(
          en: 'Try: does $n ÷ ? leave a remainder?',
          bn: 'চেষ্টা করো: ${_bn(n)} ÷ ? করলে ভাগশেষ থাকে কি?',
        ),
        LocalizedText(
          en: '$n ÷ $correct = ${n ~/ correct} exactly.',
          bn: '${_bn(n)} ÷ ${_bn(correct)} = ${_bn(n ~/ correct)}, নিঃশেষে।',
        ),
      ],
      explanation: LocalizedText(
        en: '$correct is a factor of $n because $n ÷ $correct = '
            '${n ~/ correct}.',
        bn: '${_bn(correct)} হলো ${_bn(n)}-এর উৎপাদক, কারণ ${_bn(n)} ÷ '
            '${_bn(correct)} = ${_bn(n ~/ correct)}।',
      ),
      presentation: {
        'n': n,
        'factor': correct,
        'choiceValues': values,
      },
      localizedChoices: [
        for (final v in choices) LocalizedText(en: v.toString(), bn: _bn(v)),
      ],
    );
  }
}

/// FAC.FACTOR_PAIRS: find the missing partner in a factor pair.
class FacFactorPairsGenerator implements QuestionGenerator {
  const FacFactorPairsGenerator();

  @override
  String get id => 'FAC.FACTOR_PAIRS';
  @override
  String get skillId => 'FAC.FACTOR_PAIRS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 197 + level);
    final a = rng.nextInt(2, level == 1 ? 8 : (level == 2 ? 12 : 16));
    final b = rng.nextInt(2, level == 1 ? 8 : (level == 2 ? 12 : 18));
    final n = a * b;
    // Ask for the missing partner of a.
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Complete the factor pair of $n:  $a × ▢ = $n',
        bn: '${_bn(n)}-এর উৎপাদক জোড়া পূরণ করো:  ${_bn(a)} × ▢ = ${_bn(n)}',
      ),
      correctAnswer: b.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Factor pairs multiply to make $n.',
          bn: 'উৎপাদক জোড়ার গুণফল ${_bn(n)} হয়।',
        ),
        LocalizedText(
          en: 'Number sentence: $n ÷ $a = ?',
          bn: 'গাণিতিক বাক্য: ${_bn(n)} ÷ ${_bn(a)} = ?',
        ),
        LocalizedText(
          en: 'The missing factor is $b.',
          bn: 'অনুপস্থিত উৎপাদক ${_bn(b)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a × $b = $n, so ($a, $b) is a factor pair of $n.',
        bn: '${_bn(a)} × ${_bn(b)} = ${_bn(n)}, তাই (${_bn(a)}, ${_bn(b)}) '
            '${_bn(n)}-এর একটি উৎপাদক জোড়া।',
      ),
      presentation: {'a': n, 'b': a, 'op': '/', 'pairA': a, 'pairB': b},
    );
  }
}

/// FAC.COMMON: common factor / common multiple recognition.
class FacCommonGenerator implements QuestionGenerator {
  const FacCommonGenerator();

  @override
  String get id => 'FAC.COMMON';
  @override
  String get skillId => 'FAC.COMMON';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 199 + level);
    final askMultiple = rng.nextBool();

    if (askMultiple) {
      final a = rng.nextInt(2, level == 1 ? 5 : 8);
      final b = rng.nextInt(2, level == 1 ? 5 : 8);
      // Avoid equal bases for a clearer common-multiple question.
      final b2 = b == a ? b + 1 : b;
      final k = rng.nextInt(2, level == 1 ? 4 : 6);
      final correct = a * b2 * k;
      final cleaned = <int>[];
      var probe = 1;
      while (cleaned.length < 3) {
        final n = correct + probe;
        probe++;
        if (n <= 0 || n == correct) continue;
        if (n % a == 0 && n % b2 == 0) continue;
        if (!cleaned.contains(n)) cleaned.add(n);
      }
      final choices = rng.shuffled([correct, ...cleaned]);
      final values = choices.map((e) => e.toString()).toList();
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Which number is a common multiple of $a and $b2?',
          bn: 'কোন সংখ্যাটি ${_bn(a)} ও ${_bn(b2)}-এর সাধারণ গুণিতক?',
        ),
        correctAnswer: correct.toString(),
        choices: values,
        hints: [
          LocalizedText(
            en: 'A common multiple is in both $a’s and $b2’s multiple lists.',
            bn: 'সাধারণ গুণিতক ${_bn(a)} ও ${_bn(b2)} দুটির গুণিতক তালিকাতেই থাকে।',
          ),
          LocalizedText(
            en: 'Check divisibility by both $a and $b2.',
            bn: '${_bn(a)} ও ${_bn(b2)} দুটি দিয়েই ভাগ যায় কিনা দেখো।',
          ),
          LocalizedText(
            en: '$correct ÷ $a = ${correct ~/ a} and $correct ÷ $b2 = '
                '${correct ~/ b2}.',
            bn: '${_bn(correct)} ÷ ${_bn(a)} = ${_bn(correct ~/ a)} এবং '
                '${_bn(correct)} ÷ ${_bn(b2)} = ${_bn(correct ~/ b2)}।',
          ),
        ],
        explanation: LocalizedText(
          en: '$correct is a common multiple of $a and $b2.',
          bn: '${_bn(correct)} হলো ${_bn(a)} ও ${_bn(b2)}-এর সাধারণ গুণিতক।',
        ),
        presentation: {
          'a': a,
          'b': b2,
          'common': correct,
          'mode': 'multiple',
          'choiceValues': values,
        },
        localizedChoices: [
          for (final n in choices) LocalizedText(en: n.toString(), bn: _bn(n)),
        ],
      );
    }

    // Common factor
    final f = rng.nextInt(2, level == 1 ? 5 : 8);
    final m1 = rng.nextInt(2, level == 1 ? 5 : 7);
    final m2 = rng.nextInt(2, level == 1 ? 5 : 7);
    final n1 = f * m1;
    final n2 = f * (m2 == m1 ? m2 + 1 : m2);
    final correct = f;
    final distractors = <int>[];
    var probe = 1;
    while (distractors.length < 3) {
      final d = correct + probe;
      probe++;
      if (d <= 0 || d == correct) continue;
      if (n1 % d == 0 && n2 % d == 0) continue;
      if (!distractors.contains(d)) distractors.add(d);
    }
    final choices = rng.shuffled([correct, ...distractors]);
    final values = choices.map((e) => e.toString()).toList();
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which number is a common factor of $n1 and $n2?',
        bn: 'কোন সংখ্যাটি ${_bn(n1)} ও ${_bn(n2)}-এর সাধারণ উৎপাদক?',
      ),
      correctAnswer: correct.toString(),
      choices: values,
      hints: [
        LocalizedText(
          en: 'List factors of $n1 and of $n2, then look for shared ones.',
          bn: '${_bn(n1)} ও ${_bn(n2)}-এর উৎপাদক তালিকা করে মিল খুঁজো।',
        ),
        const LocalizedText(
          en: 'A common factor divides both numbers exactly.',
          bn: 'সাধারণ উৎপাদক দুটি সংখ্যাকেই নিঃশেষে ভাগ করে।',
        ),
        LocalizedText(
          en: '$correct divides both $n1 and $n2.',
          bn: '${_bn(correct)} ${_bn(n1)} ও ${_bn(n2)} দুটিকেই ভাগ করে।',
        ),
      ],
      explanation: LocalizedText(
        en: '$correct is a common factor of $n1 and $n2.',
        bn: '${_bn(correct)} হলো ${_bn(n1)} ও ${_bn(n2)}-এর সাধারণ উৎপাদক।',
      ),
      presentation: {
        'a': n1,
        'b': n2,
        'common': correct,
        'mode': 'factor',
        'choiceValues': values,
      },
      localizedChoices: [
        for (final n in choices) LocalizedText(en: n.toString(), bn: _bn(n)),
      ],
    );
  }
}

/// Chapter 7 guardian: mix of FAC skills.
class Chapter7GuardianGenerator implements QuestionGenerator {
  const Chapter7GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    FacMultiplesGenerator(),
    FacFactorsGenerator(),
    FacFactorPairsGenerator(),
    FacCommonGenerator(),
  ];

  @override
  String get id => 'FAC.GUARDIAN';
  @override
  String get skillId => 'FAC.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
