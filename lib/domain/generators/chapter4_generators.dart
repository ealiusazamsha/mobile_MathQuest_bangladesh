import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 4 — Division (Division Harbour, SRS 11.4).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// DIV.SHARING: equal sharing with an exact answer.
class DivSharingGenerator implements QuestionGenerator {
  const DivSharingGenerator();

  @override
  String get id => 'DIV.SHARING';
  @override
  String get skillId => 'DIV.SHARING';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 109 + level);
    final people = rng.nextInt(2, level == 1 ? 5 : 9);
    final each = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 9 : 25));
    final total = people * each;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '$total lychees are shared equally among $people children. How many lychees does each child get?',
        bn: '${_bn(total)}টি লিচু ${_bn(people)} জন শিশুর মধ্যে সমান ভাগ করা হলো। প্রত্যেকে কতটি লিচু পাবে?',
      ),
      correctAnswer: each.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Sharing equally means division.', bn: 'সমান ভাগ মানেই ভাগ।'),
        LocalizedText(
            en: 'Number sentence: $total ÷ $people = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(total)} ÷ ${_bn(people)} = ?'),
        LocalizedText(
            en: 'Think: $people × ? = $total.',
            bn: 'ভাবো: ${_bn(people)} × ? = ${_bn(total)}।'),
      ],
      explanation: LocalizedText(
        en: '$total ÷ $people = $each, because $people × $each = $total.',
        bn: '${_bn(total)} ÷ ${_bn(people)} = ${_bn(each)}, কারণ ${_bn(people)} × ${_bn(each)} = ${_bn(total)}।',
      ),
      presentation: {'a': total, 'b': people, 'op': '/'},
    );
  }
}

/// DIV.GROUPING: how many equal groups fit (exact).
class DivGroupingGenerator implements QuestionGenerator {
  const DivGroupingGenerator();

  @override
  String get id => 'DIV.GROUPING';
  @override
  String get skillId => 'DIV.GROUPING';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 113 + level);
    final size = rng.nextInt(2, level == 1 ? 5 : 9);
    final groups = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 9 : 25));
    final total = size * groups;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A boat carries $size sacks of rice per trip. How many trips are needed to move $total sacks?',
        bn: 'একটি নৌকা প্রতিবারে ${_bn(size)} বস্তা চাল নিতে পারে। ${_bn(total)} বস্তা নিতে কতবার যেতে হবে?',
      ),
      correctAnswer: groups.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Making equal groups is also division.',
            bn: 'সমান দলে ভাগ করাও ভাগ অঙ্ক।'),
        LocalizedText(
            en: 'Number sentence: $total ÷ $size = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(total)} ÷ ${_bn(size)} = ?'),
        LocalizedText(
            en: 'Count how many times $size fits into $total.',
            bn: '${_bn(total)}-এর মধ্যে ${_bn(size)} কতবার আছে গুনে দেখো।'),
      ],
      explanation: LocalizedText(
        en: '$total ÷ $size = $groups trips, because $groups × $size = $total.',
        bn: '${_bn(total)} ÷ ${_bn(size)} = ${_bn(groups)} বার, কারণ ${_bn(groups)} × ${_bn(size)} = ${_bn(total)}।',
      ),
      presentation: {'a': total, 'b': size, 'op': '/'},
    );
  }
}

/// DIV.REMAINDER: quotient-and-remainder as a single choice question.
class DivRemainderGenerator implements QuestionGenerator {
  const DivRemainderGenerator();

  @override
  String get id => 'DIV.REMAINDER';
  @override
  String get skillId => 'DIV.REMAINDER';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 127 + level);
    final divisor = rng.nextInt(2, level == 1 ? 5 : 9);
    final quotient = rng.nextInt(2, level == 1 ? 5 : (level == 2 ? 9 : 25));
    final remainder = rng.nextInt(1, divisor - 1 < 1 ? 1 : divisor - 1);
    final dividend = divisor * quotient + remainder;

    // Distinct (quotient, remainder) options; exactly one is correct.
    final options = <(int, int)>[(quotient, remainder)];
    final candidates = <(int, int)>[
      (quotient + 1, remainder),
      (quotient, remainder == 1 ? remainder + 1 : remainder - 1),
      (quotient - 1 > 0 ? quotient - 1 : quotient + 2, remainder),
      (quotient, 0),
    ];
    for (final c in candidates) {
      if (options.length >= 4) break;
      if (!options.contains(c) && c.$2 >= 0 && c.$2 < divisor + 2) {
        options.add(c);
      }
    }
    final shuffled = rng.shuffled(options);
    String valueOf((int, int) o) => '${o.$1}r${o.$2}';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '$dividend ÷ $divisor — what are the quotient and the remainder?',
        bn: '${_bn(dividend)} ÷ ${_bn(divisor)} — ভাগফল ও ভাগশেষ কত?',
      ),
      correctAnswer: valueOf((quotient, remainder)),
      choices: shuffled.map(valueOf).toList(),
      hints: [
        LocalizedText(
            en: 'Find the biggest multiple of $divisor that fits inside $dividend.',
            bn: '${_bn(dividend)}-এর মধ্যে ${_bn(divisor)}-এর সবচেয়ে বড় গুণিতকটি খোঁজো।'),
        LocalizedText(
            en: '$divisor × $quotient = ${divisor * quotient}. What is left over?',
            bn: '${_bn(divisor)} × ${_bn(quotient)} = ${_bn(divisor * quotient)}। কত বাকি থাকে?'),
        const LocalizedText(
            en: 'The remainder is always smaller than the divisor.',
            bn: 'ভাগশেষ সবসময় ভাজকের চেয়ে ছোট।'),
      ],
      explanation: LocalizedText(
        en: '$dividend ÷ $divisor gives quotient $quotient and remainder $remainder, because $divisor × $quotient + $remainder = $dividend.',
        bn: '${_bn(dividend)} ÷ ${_bn(divisor)}-এ ভাগফল ${_bn(quotient)} এবং ভাগশেষ ${_bn(remainder)}, কারণ ${_bn(divisor)} × ${_bn(quotient)} + ${_bn(remainder)} = ${_bn(dividend)}।',
      ),
      presentation: {
        'dividend': dividend,
        'divisor': divisor,
        'quotient': quotient,
        'remainder': remainder,
        'choiceValues': shuffled.map(valueOf).toList(),
      },
      localizedChoices: [
        for (final o in shuffled)
          LocalizedText(
            en: 'Quotient ${o.$1}, remainder ${o.$2}',
            bn: 'ভাগফল ${_bn(o.$1)}, ভাগশেষ ${_bn(o.$2)}',
          ),
      ],
    );
  }
}

/// DIV.LONG: multi-digit ÷ single-digit, exact (long-division procedure).
class DivLongGenerator implements QuestionGenerator {
  const DivLongGenerator();

  @override
  String get id => 'DIV.LONG';
  @override
  String get skillId => 'DIV.LONG';
  @override
  String get questionType => 'vertical_operation';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 131 + level);
    final divisor = rng.nextInt(2, 9);
    final quotient = switch (level) {
      1 => rng.nextInt(11, 49),
      2 => rng.nextInt(51, 166),
      _ => rng.nextInt(167, 1200),
    };
    final dividend = divisor * quotient;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Divide: $dividend ÷ $divisor',
        bn: 'ভাগ করো: ${_bn(dividend)} ÷ ${_bn(divisor)}',
      ),
      correctAnswer: quotient.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Work from the left digit of the dividend, one place at a time.',
            bn: 'ভাজ্যের বাম দিকের অঙ্ক থেকে এক এক স্থান করে হিসাব করো।'),
        LocalizedText(
            en: 'How many times does $divisor go into the leading part?',
            bn: 'শুরুর অংশে ${_bn(divisor)} কতবার যায়?'),
        LocalizedText(
            en: 'Check as you go: quotient × $divisor must give back $dividend.',
            bn: 'যাচাই করে এগোও: ভাগফল × ${_bn(divisor)} দিলে ${_bn(dividend)} ফিরে আসবে।'),
      ],
      explanation: LocalizedText(
        en: '$dividend ÷ $divisor = $quotient exactly, because $quotient × $divisor = $dividend.',
        bn: '${_bn(dividend)} ÷ ${_bn(divisor)} = ${_bn(quotient)}, কোনো ভাগশেষ নেই, কারণ ${_bn(quotient)} × ${_bn(divisor)} = ${_bn(dividend)}।',
      ),
      presentation: {
        'operands': [dividend, divisor],
        'operator': '÷'
      },
    );
  }
}

/// DIV.WORD_PROBLEMS: one-step division stories (exact answers).
class DivWordProblemGenerator implements QuestionGenerator {
  const DivWordProblemGenerator();

  @override
  String get id => 'DIV.WORD_PROBLEMS';
  @override
  String get skillId => 'DIV.WORD_PROBLEMS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 137 + level);
    final classes = rng.nextInt(2, level == 1 ? 4 : 8);
    final perClass = rng.nextInt(level == 1 ? 3 : 5, level == 2 ? 12 : 30);
    final total = classes * perClass;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A school received $total new books to share equally among $classes classes. How many books does each class get?',
        bn: 'একটি বিদ্যালয় ${_bn(total)}টি নতুন বই পেল, যা ${_bn(classes)}টি শ্রেণির মধ্যে সমান ভাগ হবে। প্রতিটি শ্রেণি কতটি বই পাবে?',
      ),
      correctAnswer: perClass.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: '"Share equally" tells you to divide.',
            bn: '"সমান ভাগ" মানেই ভাগ করতে হবে।'),
        LocalizedText(
            en: 'Number sentence: $total ÷ $classes = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(total)} ÷ ${_bn(classes)} = ?'),
        LocalizedText(
            en: 'Check with multiplication: $classes × ? = $total.',
            bn: 'গুণ দিয়ে যাচাই করো: ${_bn(classes)} × ? = ${_bn(total)}।'),
      ],
      explanation: LocalizedText(
        en: '$total ÷ $classes = $perClass books per class.',
        bn: '${_bn(total)} ÷ ${_bn(classes)} = প্রতি শ্রেণিতে ${_bn(perClass)}টি বই।',
      ),
      presentation: {'a': total, 'b': classes, 'op': '/'},
    );
  }
}

/// Chapter 4 guardian: deterministic mix of the five harbour skills.
class Chapter4GuardianGenerator implements QuestionGenerator {
  const Chapter4GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    DivSharingGenerator(),
    DivGroupingGenerator(),
    DivRemainderGenerator(),
    DivLongGenerator(),
    DivWordProblemGenerator(),
  ];

  @override
  String get id => 'DIV.GUARDIAN';
  @override
  String get skillId => 'DIV.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
