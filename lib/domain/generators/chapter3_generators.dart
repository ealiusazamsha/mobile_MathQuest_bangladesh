import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 3 — Multiplication (Multiplication Forest, SRS 11.3).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// MUL.FACTS: multiplication facts appropriate to Class Four.
class MulFactsGenerator implements QuestionGenerator {
  const MulFactsGenerator();

  @override
  String get id => 'MUL.FACTS';
  @override
  String get skillId => 'MUL.FACTS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 89 + level);
    final (int a, int b) = switch (level) {
      1 => (rng.nextInt(2, 5), rng.nextInt(2, 10)),
      2 => (rng.nextInt(6, 10), rng.nextInt(2, 10)),
      _ => (rng.nextInt(11, 19), rng.nextInt(2, 9)),
    };
    final answer = a * b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'What is $a × $b?',
        bn: '${_bn(a)} × ${_bn(b)} কত?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        LocalizedText(
            en: '$a × $b means $b groups of $a.',
            bn: '${_bn(a)} × ${_bn(b)} মানে ${_bn(a)}-এর ${_bn(b)}টি দল।'),
        LocalizedText(
            en: 'You can add $a again and again, $b times.',
            bn: '${_bn(a)}-কে ${_bn(b)} বার বার যোগ করতে পারো।'),
        LocalizedText(
            en: 'Use a smaller step: $a × ${b - 1} = ${a * (b - 1)}, then add $a.',
            bn: 'ছোট ধাপ নাও: ${_bn(a)} × ${_bn(b - 1)} = ${_bn(a * (b - 1))}, তারপর ${_bn(a)} যোগ করো।'),
      ],
      explanation: LocalizedText(
        en: '$a × $b = $answer, the same as adding $a a total of $b times.',
        bn: '${_bn(a)} × ${_bn(b)} = ${_bn(answer)}, অর্থাৎ ${_bn(a)}-কে মোট ${_bn(b)} বার যোগ করার সমান।',
      ),
      presentation: {'a': a, 'b': b, 'op': '*'},
    );
  }
}

/// MUL.EQUAL_GROUPS: total of equal groups (repeated addition meaning).
class EqualGroupsGenerator implements QuestionGenerator {
  const EqualGroupsGenerator();

  @override
  String get id => 'MUL.EQUAL_GROUPS';
  @override
  String get skillId => 'MUL.EQUAL_GROUPS';
  @override
  String get questionType => 'numeric_entry';

  static const _containers = [
    ('baskets', 'ঝুড়ি'),
    ('boxes', 'বাক্স'),
    ('plates', 'থালা'),
    ('bags', 'ব্যাগ'),
  ];
  static const _things = [
    ('mangoes', 'আম'),
    ('lychees', 'লিচু'),
    ('guavas', 'পেয়ারা'),
    ('marbles', 'মার্বেল'),
  ];

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 97 + level);
    final groups = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 9 : 12));
    final size = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 9 : 12));
    final container = rng.pick(_containers);
    final thing = rng.pick(_things);
    final answer = groups * size;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'There are $groups ${container.$1}, each holding $size ${thing.$1}. How many ${thing.$1} in total?',
        bn: '${_bn(groups)}টি ${container.$2} আছে, প্রতিটিতে ${_bn(size)}টি ${thing.$2}। মোট কতটি ${thing.$2}?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Equal groups mean multiplication.', bn: 'সমান দল মানেই গুণ।'),
        LocalizedText(
            en: 'Multiply the number of groups by the size of each group: $groups × $size.',
            bn: 'দলের সংখ্যাকে প্রতিটি দলের আকার দিয়ে গুণ করো: ${_bn(groups)} × ${_bn(size)}।'),
        LocalizedText(
            en: 'Count up by $size, a total of $groups times.',
            bn: '${_bn(size)} করে গুনে যাও, মোট ${_bn(groups)} বার।'),
      ],
      explanation: LocalizedText(
        en: '$groups ${container.$1} × $size ${thing.$1} each = $answer ${thing.$1}.',
        bn: '${_bn(groups)}টি ${container.$2} × প্রতিটিতে ${_bn(size)}টি = মোট ${_bn(answer)}টি ${thing.$2}।',
      ),
      presentation: {'a': groups, 'b': size, 'op': '*'},
    );
  }
}

/// MUL.ARRAYS: rows × columns from a rendered dot array.
class ArraysGenerator implements QuestionGenerator {
  const ArraysGenerator();

  @override
  String get id => 'MUL.ARRAYS';
  @override
  String get skillId => 'MUL.ARRAYS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 101 + level);
    final rows = rng.nextInt(2, level == 1 ? 4 : (level == 2 ? 6 : 9));
    final cols = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 8 : 10));
    final answer = rows * cols;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'The seedlings are planted in $rows rows with $cols in each row. How many seedlings are there?',
        bn: 'চারাগুলো ${_bn(rows)} সারিতে লাগানো, প্রতি সারিতে ${_bn(cols)}টি। মোট কতটি চারা?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'An array shows multiplication: rows × columns.',
            bn: 'সারিবিন্যাস গুণ দেখায়: সারি × কলাম।'),
        LocalizedText(
            en: 'Count one row ($cols), then multiply by the number of rows ($rows).',
            bn: 'একটি সারি গোনো (${_bn(cols)}), তারপর সারির সংখ্যা (${_bn(rows)}) দিয়ে গুণ করো।'),
        LocalizedText(
            en: '$rows × $cols is the same as $cols × $rows.',
            bn: '${_bn(rows)} × ${_bn(cols)} আর ${_bn(cols)} × ${_bn(rows)} একই।'),
      ],
      explanation: LocalizedText(
        en: '$rows rows × $cols columns = $answer seedlings.',
        bn: '${_bn(rows)} সারি × ${_bn(cols)} কলাম = ${_bn(answer)}টি চারা।',
      ),
      presentation: {
        'a': rows,
        'b': cols,
        'op': '*',
        'arrayRows': rows,
        'arrayCols': cols,
      },
    );
  }
}

/// MUL.MULTI_DIGIT: multi-digit × single-digit (level 3: 2-digit × 2-digit).
class MulMultiDigitGenerator implements QuestionGenerator {
  const MulMultiDigitGenerator();

  @override
  String get id => 'MUL.MULTI_DIGIT';
  @override
  String get skillId => 'MUL.MULTI_DIGIT';
  @override
  String get questionType => 'vertical_operation';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 103 + level);
    final (int a, int b) = switch (level) {
      1 => (rng.nextInt(12, 49), rng.nextInt(2, 5)),
      2 => (rng.nextInt(112, 499), rng.nextInt(2, 9)),
      _ => (rng.nextInt(12, 99), rng.nextInt(11, 49)),
    };
    final answer = a * b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Multiply: $a × $b',
        bn: 'গুণ করো: ${_bn(a)} × ${_bn(b)}',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Multiply the ones digit first, then the tens, carrying when needed.',
            bn: 'আগে এককের অঙ্ক গুণ করো, তারপর দশক — দরকার হলে হাতে রাখো।'),
        LocalizedText(
            en: 'Break the first number by place value: $a × $b = ${a - a % 10} × $b + ${a % 10} × $b.',
            bn: 'প্রথম সংখ্যাটিকে স্থানীয় মানে ভাঙো: ${_bn(a)} × ${_bn(b)} = ${_bn(a - a % 10)} × ${_bn(b)} + ${_bn(a % 10)} × ${_bn(b)}।'),
        LocalizedText(
            en: 'The ones digit of the answer is ${answer % 10}.',
            bn: 'উত্তরের এককের অঙ্কটি ${_bn(answer % 10)}।'),
      ],
      explanation: LocalizedText(
        en: '$a × $b = $answer. Multiply place by place and add the partial products.',
        bn: '${_bn(a)} × ${_bn(b)} = ${_bn(answer)}। স্থান ধরে ধরে গুণ করে আংশিক গুণফলগুলো যোগ করো।',
      ),
      presentation: {
        'operands': [a, b],
        'operator': '×'
      },
    );
  }
}

/// MUL.WORD_PROBLEMS: one-step multiplication stories.
class MulWordProblemGenerator implements QuestionGenerator {
  const MulWordProblemGenerator();

  @override
  String get id => 'MUL.WORD_PROBLEMS';
  @override
  String get skillId => 'MUL.WORD_PROBLEMS';
  @override
  String get questionType => 'numeric_entry';

  static const _names = [
    ('Rahim', 'রাহিম'),
    ('Fatema', 'ফাতেমা'),
    ('Karim', 'করিম'),
    ('Ayesha', 'আয়েশা'),
  ];

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 107 + level);
    final name = rng.pick(_names);
    final (int count, int price) = switch (level) {
      1 => (rng.nextInt(2, 5), rng.nextInt(2, 9)),
      2 => (rng.nextInt(3, 9), rng.nextInt(5, 25)),
      _ => (rng.nextInt(4, 12), rng.nextInt(12, 60)),
    };
    final answer = count * price;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '${name.$1} buys $count notebooks. Each notebook costs $price taka. How much does ${name.$1} pay in total?',
        bn: '${name.$2} ${_bn(count)}টি খাতা কিনল। প্রতিটি খাতার দাম ${_bn(price)} টাকা। ${name.$2} মোট কত টাকা দিল?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Same price many times means multiplication.',
            bn: 'একই দাম বারবার মানে গুণ।'),
        LocalizedText(
            en: 'Number sentence: $count × $price = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(count)} × ${_bn(price)} = ?'),
        LocalizedText(
            en: 'Add $price a total of $count times if that helps.',
            bn: 'সুবিধা হলে ${_bn(price)}-কে ${_bn(count)} বার যোগ করো।'),
      ],
      explanation: LocalizedText(
        en: '$count × $price = $answer taka.',
        bn: '${_bn(count)} × ${_bn(price)} = ${_bn(answer)} টাকা।',
      ),
      presentation: {'a': count, 'b': price, 'op': '*'},
    );
  }
}

/// Chapter 3 guardian: deterministic mix of the five forest skills.
class Chapter3GuardianGenerator implements QuestionGenerator {
  const Chapter3GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    MulFactsGenerator(),
    EqualGroupsGenerator(),
    ArraysGenerator(),
    MulMultiDigitGenerator(),
    MulWordProblemGenerator(),
  ];

  @override
  String get id => 'MUL.GUARDIAN';
  @override
  String get skillId => 'MUL.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
