import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 8 — Fractions (Fraction Islands, SRS 11.8).
///
/// Class Four ranges: denominators typically 2–12, proper positive fractions,
/// same-denominator add/subtract. Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

String _frac(int n, int d) => '$n/$d';

String _fracBn(int n, int d) => '${_bn(n)}/${_bn(d)}';

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x == 0 ? 1 : x;
}

/// Proper fraction numerator for [d] at the given difficulty.
int _properNumerator(SeededRandom rng, int d, int level) {
  if (d <= 2) return 1;
  final maxN = level == 1 ? (d ~/ 2).clamp(1, d - 1) : d - 1;
  return rng.nextInt(1, maxN);
}

int _denominator(SeededRandom rng, int level) {
  final maxD = level == 1 ? 6 : (level == 2 ? 10 : 12);
  return rng.nextInt(2, maxD);
}

String _shape(SeededRandom rng) => rng.nextBool() ? 'bar' : 'circle';

List<String> _uniqueFractionChoices(
  SeededRandom rng,
  String correct,
  List<String> distractors,
) {
  final set = <String>{correct};
  for (final d in distractors) {
    if (set.length >= 4) break;
    if (d != correct) set.add(d);
  }
  var probe = 1;
  while (set.length < 4 && probe < 40) {
    final d = rng.nextInt(2, 12);
    final n = rng.nextInt(1, d - 1);
    set.add(_frac(n, d));
    probe++;
  }
  return rng.shuffled(set.toList());
}

/// FRAC.EQUAL_PARTS: count equal parts in a fraction model (or story).
class FracEqualPartsGenerator implements QuestionGenerator {
  const FracEqualPartsGenerator();

  @override
  String get id => 'FRAC.EQUAL_PARTS';
  @override
  String get skillId => 'FRAC.EQUAL_PARTS';
  @override
  String get questionType => 'fraction_model';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 211 + level);
    final d = _denominator(rng, level);
    final n = _properNumerator(rng, d, level);
    final shape = _shape(rng);

    final distractors = <int>{};
    for (final delta in [1, -1, 2, -2, d + 1, n]) {
      final v = d + delta;
      if (v >= 2 && v <= 14 && v != d) distractors.add(v);
    }
    while (distractors.length < 3) {
      final v = rng.nextInt(2, 14);
      if (v != d) distractors.add(v);
    }
    final choices = rng.shuffled([d, ...distractors.take(3)]);
    final values = choices.map((e) => e.toString()).toList();

    final shapeEn = shape == 'bar' ? 'bar of sandesh' : 'round roti';
    final shapeBn = shape == 'bar' ? 'সন্দেশের দণ্ড' : 'গোল রুটি';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'This $shapeEn is cut into equal parts. How many equal parts '
            'make the whole?',
        bn: 'এই $shapeBn সমান ভাগে কাটা। পুরো অংশ কতটি সমান ভাগে ভাগ করা?',
      ),
      correctAnswer: d.toString(),
      choices: values,
      hints: [
        const LocalizedText(
          en: 'Equal parts are the same size. Count every slice in the figure.',
          bn: 'সমান ভাগ মানে প্রতিটি টুকরো সমান। ছবিতে সব টুকরো গোনো।',
        ),
        const LocalizedText(
          en: 'The denominator of a fraction tells how many equal parts '
              'make one whole.',
          bn: 'ভগ্নাংশের হর বলে এক সম্পূর্ণ কতটি সমান ভাগে ভাগ।',
        ),
        LocalizedText(
          en: 'Count carefully — there are $d equal parts.',
          bn: 'সাবধানে গোনো — সমান ভাগ ${_bn(d)}টি।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The whole is divided into $d equal parts, so the answer is $d. '
            '(The shaded part ${_frac(n, d)} uses $n of those parts.)',
        bn: 'পুরো অংশ ${_bn(d)}টি সমান ভাগে ভাগ, তাই উত্তর ${_bn(d)}। '
            '(ছায়া ${_fracBn(n, d)} সেই ভাগের ${_bn(n)}টি ব্যবহার করে।)',
      ),
      presentation: {
        'numerator': n,
        'denominator': d,
        'shaded': n,
        'shape': shape,
        'choiceValues': values,
      },
      localizedChoices: [
        for (final v in choices) LocalizedText(en: v.toString(), bn: _bn(v)),
      ],
    );
  }
}

/// FRAC.REPRESENT: name the shaded fraction from a model.
class FracRepresentGenerator implements QuestionGenerator {
  const FracRepresentGenerator();

  @override
  String get id => 'FRAC.REPRESENT';
  @override
  String get skillId => 'FRAC.REPRESENT';
  @override
  String get questionType => 'fraction_model';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 223 + level);
    final d = _denominator(rng, level);
    final n = _properNumerator(rng, d, level);
    final shape = _shape(rng);
    final correct = _frac(n, d);

    final distractors = <String>[
      _frac(d - n == n ? (n == 1 ? 2 : n - 1) : d - n, d),
      _frac(n, d == 2 ? 3 : d - 1),
      _frac(n == 1 ? 2 : n - 1, d),
      _frac(1, d),
    ];
    final choices = _uniqueFractionChoices(rng, correct, distractors);

    final shapeEn = shape == 'bar' ? 'chocolate bar' : 'pie';
    final shapeBn = shape == 'bar' ? 'চকলেটের দণ্ড' : 'পাই';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'What fraction of the $shapeEn is shaded?',
        bn: '$shapeBn-এর কত অংশ ছায়াযুক্ত?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Numerator = shaded parts. Denominator = total equal parts.',
          bn: 'লব = ছায়াযুক্ত ভাগ। হর = মোট সমান ভাগ।',
        ),
        const LocalizedText(
          en: 'Count the shaded slices, then count all slices.',
          bn: 'আগে ছায়াযুক্ত টুকরো গোনো, তারপর সব টুকরো গোনো।',
        ),
        LocalizedText(
          en: '$n parts are shaded out of $d equal parts → ${_frac(n, d)}.',
          bn: '${_bn(d)}টি সমান ভাগের মধ্যে ${_bn(n)}টি ছায়াযুক্ত → '
              '${_fracBn(n, d)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$n of $d equal parts are shaded, so the fraction is ${_frac(n, d)}.',
        bn: '${_bn(d)}টি সমান ভাগের ${_bn(n)}টি ছায়াযুক্ত, তাই ভগ্নাংশ '
            '${_fracBn(n, d)}।',
      ),
      presentation: {
        'numerator': n,
        'denominator': d,
        'shaded': n,
        'shape': shape,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices)
          LocalizedText(
            en: c,
            bn: BanglaDigits.toBangla(c),
          ),
      ],
    );
  }
}

/// FRAC.COMPARE: compare two proper fractions (same denominator or unit).
class FracCompareGenerator implements QuestionGenerator {
  const FracCompareGenerator();

  @override
  String get id => 'FRAC.COMPARE';
  @override
  String get skillId => 'FRAC.COMPARE';
  @override
  String get questionType => 'choose_comparison';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 227 + level);

    late int n1, d1, n2, d2;
    if (level == 1 || rng.nextBool()) {
      // Same denominator — Class Four core. Need d>=3 for two distinct proper nums.
      d1 = _denominator(rng, level);
      if (d1 < 3) d1 = 3;
      d2 = d1;
      // Use full 1..d-1 range so two distinct numerators always exist.
      n1 = rng.nextInt(1, d1 - 1);
      if (level == 3 && rng.nextInt(0, 4) == 0) {
        n2 = n1; // occasional equality
      } else {
        do {
          n2 = rng.nextInt(1, d2 - 1);
        } while (n2 == n1);
      }
    } else {
      // Unit fractions with different denominators.
      n1 = 1;
      n2 = 1;
      d1 = rng.nextInt(2, level == 2 ? 8 : 12);
      do {
        d2 = rng.nextInt(2, level == 2 ? 8 : 12);
      } while (d2 == d1);
    }

    final left = n1 / d1;
    final right = n2 / d2;
    final answer = left < right ? '<' : (left > right ? '>' : '=');
    final a = _frac(n1, d1);
    final b = _frac(n2, d2);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Compare the fractions:\n$a  ▢  $b',
        bn: 'ভগ্নাংশ তুলনা করো:\n${_fracBn(n1, d1)}  ▢  ${_fracBn(n2, d2)}',
      ),
      correctAnswer: answer,
      choices: const ['<', '>', '='],
      hints: [
        LocalizedText(
          en: d1 == d2
              ? 'Same denominator: the larger numerator is the larger fraction.'
              : 'For unit fractions, the larger denominator means a smaller piece.',
          bn: d1 == d2
              ? 'হর একই হলে বড় লব মানে বড় ভগ্নাংশ।'
              : 'একক ভগ্নাংশে বড় হর মানে ছোট টুকরো।',
        ),
        LocalizedText(
          en: 'Think of sharing a roti: ${_frac(n1, d1)} vs ${_frac(n2, d2)}.',
          bn: 'রুটি ভাগের কথা ভাবো: ${_fracBn(n1, d1)} বনাম ${_fracBn(n2, d2)}।',
        ),
        LocalizedText(
          en: '$a is ${answer == '=' ? 'equal to' : (answer == '<' ? 'less than' : 'greater than')} $b.',
          bn: '${_fracBn(n1, d1)} ${_fracBn(n2, d2)}-এর '
              '${answer == '=' ? 'সমান' : (answer == '<' ? 'ছোট' : 'বড়')}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a $answer $b because '
            '${d1 == d2 ? '$n1 ${answer == '=' ? 'equals' : (answer == '<' ? 'is less than' : 'is greater than')} $n2 with denominator $d1' : '1/$d1 ${answer == '<' ? 'is smaller than' : (answer == '>' ? 'is larger than' : 'equals')} 1/$d2'}.',
        bn: '${_fracBn(n1, d1)} $answer ${_fracBn(n2, d2)}, কারণ '
            '${d1 == d2 ? 'একই হরে ${_bn(n1)} ${_bn(n2)}-এর ${answer == '=' ? 'সমান' : (answer == '<' ? 'ছোট' : 'বড়')}' : '১/${_bn(d1)} ১/${_bn(d2)}-এর ${answer == '<' ? 'ছোট' : (answer == '>' ? 'বড়' : 'সমান')}'}.',
      ),
      presentation: {
        'a': a,
        'b': b,
        'n1': n1,
        'd1': d1,
        'n2': n2,
        'd2': d2,
      },
    );
  }
}

/// FRAC.EQUIVALENT: recognize an equivalent fraction.
class FracEquivalentGenerator implements QuestionGenerator {
  const FracEquivalentGenerator();

  @override
  String get id => 'FRAC.EQUIVALENT';
  @override
  String get skillId => 'FRAC.EQUIVALENT';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 233 + level);

    final k = level == 1 ? 2 : rng.nextInt(2, level == 2 ? 3 : 4);
    final baseD = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 6 : 8));
    final baseN = _properNumerator(rng, baseD, level);
    final g = _gcd(baseN, baseD);
    final n = baseN ~/ g;
    final d = baseD ~/ g;
    // Rebuild so n/d is in lowest terms, then scale.
    final correctN = n * k;
    final correctD = d * k;
    final correct = _frac(correctN, correctD);
    final given = _frac(n, d);

    final distractors = <String>[
      _frac(correctN, correctD + k),
      _frac(correctN + 1, correctD),
      _frac(n * (k + 1), d * k),
      _frac(n, d * k),
    ];
    final choices = _uniqueFractionChoices(rng, correct, distractors);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which fraction is equivalent to $given?',
        bn: '${_fracBn(n, d)}-এর সমতুল্য ভগ্নাংশ কোনটি?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Multiply (or divide) the numerator and denominator by the '
              'same number.',
          bn: 'লব ও হরকে একই সংখ্যা দিয়ে গুণ (বা ভাগ) করো।',
        ),
        LocalizedText(
          en: 'Try multiplying both parts of $given by $k.',
          bn: '${_fracBn(n, d)}-এর দুই অংশকে ${_bn(k)} দিয়ে গুণ করে দেখো।',
        ),
        LocalizedText(
          en: '$n × $k = $correctN and $d × $k = $correctD, so $correct.',
          bn: '${_bn(n)} × ${_bn(k)} = ${_bn(correctN)} এবং ${_bn(d)} × '
              '${_bn(k)} = ${_bn(correctD)}, তাই ${_fracBn(correctN, correctD)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$given = $correct because $n × $k = $correctN and '
            '$d × $k = $correctD.',
        bn: '${_fracBn(n, d)} = ${_fracBn(correctN, correctD)}, কারণ '
            '${_bn(n)} × ${_bn(k)} = ${_bn(correctN)} এবং '
            '${_bn(d)} × ${_bn(k)} = ${_bn(correctD)}।',
      ),
      presentation: {
        'givenN': n,
        'givenD': d,
        'factor': k,
        'numerator': correctN,
        'denominator': correctD,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices)
          LocalizedText(en: c, bn: BanglaDigits.toBangla(c)),
      ],
    );
  }
}

/// FRAC.ADD_SUB: add or subtract proper fractions with the same denominator.
class FracAddSubGenerator implements QuestionGenerator {
  const FracAddSubGenerator();

  @override
  String get id => 'FRAC.ADD_SUB';
  @override
  String get skillId => 'FRAC.ADD_SUB';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 239 + level);
    // Need at least 3 parts so two positive proper pieces can add/subtract.
    final rawD = _denominator(rng, level);
    final d = rawD < 3 ? 3 : rawD;
    final isAdd = level == 1 ? true : rng.nextBool();

    late int n1, n2, resultN;
    if (isAdd) {
      // Prefer proper sums; allow a whole (resultN == d) only at level 3.
      final maxSum = level == 3 ? d : d - 1;
      n1 = rng.nextInt(1, maxSum - 1);
      n2 = rng.nextInt(1, maxSum - n1);
      resultN = n1 + n2;
    } else {
      n1 = rng.nextInt(2, d - 1);
      n2 = rng.nextInt(1, n1 - 1);
      resultN = n1 - n2;
    }

    final op = isAdd ? '+' : '−';
    final correct = _frac(resultN, d);
    final distractors = <String>[
      _frac(resultN, d * 2),
      _frac(isAdd ? n1 + n2 : (n1 - n2).abs(), d + 1),
      _frac(isAdd ? (n1 + n2 + 1).clamp(1, d) : (resultN + 1).clamp(1, d), d),
      _frac(n1, d),
    ];
    final choices = _uniqueFractionChoices(rng, correct, distractors);

    final names = rng.nextBool() ? ('Karim', 'করিম') : ('Ayesha', 'আয়েশা');

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: isAdd
            ? '${names.$1} ate ${_frac(n1, d)} of a jackfruit cake and later '
                'ate ${_frac(n2, d)} more. How much did ${names.$1} eat in total?'
            : '${names.$1} had ${_frac(n1, d)} of a bowl of payesh and gave '
                '${_frac(n2, d)} to a friend. How much is left?',
        bn: isAdd
            ? '${names.$2} কাঁঠালের কেকের ${_fracBn(n1, d)} খেল এবং পরে আরও '
                '${_fracBn(n2, d)} খেল। মোট কত অংশ খেল?'
            : '${names.$2}-এর পায়েসের ${_fracBn(n1, d)} ছিল এবং বন্ধুকে '
                '${_fracBn(n2, d)} দিল। কত অংশ বাকি?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        LocalizedText(
          en: 'Same denominator: $op the numerators and keep the denominator.',
          bn: 'হর একই হলে লব $op করো, হর অপরিবর্তিত রাখো।',
        ),
        LocalizedText(
          en: 'Compute $n1 $op $n2 for the numerator; denominator stays $d.',
          bn: 'লবের জন্য ${_bn(n1)} $op ${_bn(n2)}; হর ${_bn(d)}-ই থাকবে।',
        ),
        LocalizedText(
          en: '$n1 $op $n2 = $resultN, so the answer is ${_frac(resultN, d)}.',
          bn: '${_bn(n1)} $op ${_bn(n2)} = ${_bn(resultN)}, তাই উত্তর '
              '${_fracBn(resultN, d)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '${_frac(n1, d)} $op ${_frac(n2, d)} = ${_frac(resultN, d)} '
            '(add/subtract numerators; denominator $d unchanged).',
        bn: '${_fracBn(n1, d)} $op ${_fracBn(n2, d)} = ${_fracBn(resultN, d)} '
            '(লব $op হয়; হর ${_bn(d)} অপরিবর্তিত)।',
      ),
      presentation: {
        'n1': n1,
        'n2': n2,
        'denominator': d,
        'op': isAdd ? '+' : '-',
        'resultN': resultN,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices)
          LocalizedText(en: c, bn: BanglaDigits.toBangla(c)),
      ],
    );
  }
}

/// Chapter 8 guardian: mix of FRAC skills.
class Chapter8GuardianGenerator implements QuestionGenerator {
  const Chapter8GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    FracEqualPartsGenerator(),
    FracRepresentGenerator(),
    FracCompareGenerator(),
    FracEquivalentGenerator(),
    FracAddSubGenerator(),
  ];

  @override
  String get id => 'FRAC.GUARDIAN';
  @override
  String get skillId => 'FRAC.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
