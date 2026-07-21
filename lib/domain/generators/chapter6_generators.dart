import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 6 — Mathematical Symbols (Symbol Temple, SRS 11.6).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// SYM.OPERATIONS: choose the missing operation symbol.
class SymOperationsGenerator implements QuestionGenerator {
  const SymOperationsGenerator();

  @override
  String get id => 'SYM.OPERATIONS';
  @override
  String get skillId => 'SYM.OPERATIONS';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 167 + level);
    final ops = ['+', '-', '×', '÷'];
    final op = ops[rng.nextInt(0, 3)];

    late final int a;
    late final int b;
    late final int result;
    switch (op) {
      case '+':
        a = rng.nextInt(level == 1 ? 5 : 20, level == 3 ? 200 : 80);
        b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 150 : 60);
        result = a + b;
      case '-':
        b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 120 : 50);
        a = b + rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 150 : 60);
        result = a - b;
      case '×':
        a = rng.nextInt(2, level == 1 ? 6 : 9);
        b = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 9 : 12));
        result = a * b;
      default:
        b = rng.nextInt(2, level == 1 ? 5 : 9);
        result = rng.nextInt(2, level == 1 ? 6 : 12);
        a = b * result;
    }

    final choices = rng.shuffled(ops);
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Which symbol belongs in the box?\n$a ▢ $b = $result',
        bn: 'বাক্সে কোন চিহ্ন বসবে?\n${_bn(a)} ▢ ${_bn(b)} = ${_bn(result)}',
      ),
      correctAnswer: op,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Try each symbol and see which one makes the equation true.',
          bn: 'প্রতিটি চিহ্ন দিয়ে দেখো কোনটিতে সমীকরণ সত্য হয়।',
        ),
        LocalizedText(
          en: 'Check whether $a and $b can make $result.',
          bn: '${_bn(a)} ও ${_bn(b)} দিয়ে ${_bn(result)} হয় কিনা দেখো।',
        ),
        LocalizedText(
          en: 'The correct symbol is $op.',
          bn: 'সঠিক চিহ্নটি $op।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a $op $b = $result, so the missing symbol is $op.',
        bn: '${_bn(a)} $op ${_bn(b)} = ${_bn(result)}, তাই অনুপস্থিত চিহ্ন $op।',
      ),
      presentation: {
        'a': a,
        'b': b,
        'result': result,
        'op': op,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final s in choices) LocalizedText(en: s, bn: s),
      ],
    );
  }
}

/// SYM.COMPARISON: compare two simple expressions with <, >, =.
class SymComparisonGenerator implements QuestionGenerator {
  const SymComparisonGenerator();

  @override
  String get id => 'SYM.COMPARISON';
  @override
  String get skillId => 'SYM.COMPARISON';
  @override
  String get questionType => 'choose_comparison';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 173 + level);

    int evalOp(String op, int x, int y) => switch (op) {
          '+' => x + y,
          '-' => x - y,
          '×' => x * y,
          _ => x ~/ y,
        };

    String pickOp() {
      final ops = level == 1 ? ['+', '-'] : ['+', '-', '×'];
      return ops[rng.nextInt(0, ops.length - 1)];
    }

    late int a1, b1, a2, b2;
    late String op1, op2;
    late int left, right;
    // Ensure non-negative subtraction and exact division-free ops here.
    do {
      op1 = pickOp();
      op2 = pickOp();
      a1 = rng.nextInt(2, level == 3 ? 40 : 20);
      b1 = rng.nextInt(1, level == 3 ? 20 : 12);
      a2 = rng.nextInt(2, level == 3 ? 40 : 20);
      b2 = rng.nextInt(1, level == 3 ? 20 : 12);
      if (op1 == '-' && a1 < b1) {
        final t = a1;
        a1 = b1;
        b1 = t;
      }
      if (op2 == '-' && a2 < b2) {
        final t = a2;
        a2 = b2;
        b2 = t;
      }
      left = evalOp(op1, a1, b1);
      right = evalOp(op2, a2, b2);
    } while (left < 0 || right < 0);

    final answer = left < right ? '<' : (left > right ? '>' : '=');
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Compare the two sides:\n$a1 $op1 $b1  ▢  $a2 $op2 $b2',
        bn: 'দুই দিক তুলনা করো:\n${_bn(a1)} $op1 ${_bn(b1)}  ▢  '
            '${_bn(a2)} $op2 ${_bn(b2)}',
      ),
      correctAnswer: answer,
      choices: const ['<', '>', '='],
      hints: [
        const LocalizedText(
          en: 'Work out the value of each side first.',
          bn: 'আগে প্রতিটি দিকের মান হিসাব করো।',
        ),
        LocalizedText(
          en: 'Left side equals $left.',
          bn: 'বাম দিকের মান ${_bn(left)}।',
        ),
        LocalizedText(
          en: 'Right side equals $right.',
          bn: 'ডান দিকের মান ${_bn(right)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a1 $op1 $b1 = $left and $a2 $op2 $b2 = $right, so '
            '$left $answer $right.',
        bn: '${_bn(a1)} $op1 ${_bn(b1)} = ${_bn(left)} এবং ${_bn(a2)} $op2 '
            '${_bn(b2)} = ${_bn(right)}, তাই ${_bn(left)} $answer ${_bn(right)}।',
      ),
      presentation: {
        'a': left,
        'b': right,
        'leftExpr': '$a1 $op1 $b1',
        'rightExpr': '$a2 $op2 $b2',
      },
    );
  }
}

/// SYM.BRACKETS: evaluate an expression with brackets.
class SymBracketsGenerator implements QuestionGenerator {
  const SymBracketsGenerator();

  @override
  String get id => 'SYM.BRACKETS';
  @override
  String get skillId => 'SYM.BRACKETS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 179 + level);
    final variant = rng.nextInt(0, 1);

    late final int answer;
    late final String exprEn;
    late final String exprBn;
    late final List<LocalizedText> hints;
    late final LocalizedText explanation;
    late final Map<String, Object> presentation;

    if (variant == 0) {
      // (a + b) × c
      final a = rng.nextInt(2, level == 1 ? 9 : 20);
      final b = rng.nextInt(2, level == 1 ? 9 : 20);
      final c = rng.nextInt(2, level == 1 ? 5 : 9);
      final inner = a + b;
      answer = inner * c;
      exprEn = '($a + $b) × $c';
      exprBn = '(${_bn(a)} + ${_bn(b)}) × ${_bn(c)}';
      hints = [
        const LocalizedText(
          en: 'Brackets first: work inside ( ) before multiplying.',
          bn: 'আগে বন্ধনী: গুণের আগে ( )-এর ভেতর হিসাব করো।',
        ),
        LocalizedText(
          en: 'Inside the brackets: $a + $b = $inner.',
          bn: 'বন্ধনীর ভেতর: ${_bn(a)} + ${_bn(b)} = ${_bn(inner)}।',
        ),
        LocalizedText(
          en: 'Then $inner × $c = ?',
          bn: 'তারপর ${_bn(inner)} × ${_bn(c)} = ?',
        ),
      ];
      explanation = LocalizedText(
        en: '($a + $b) × $c = $inner × $c = $answer.',
        bn: '(${_bn(a)} + ${_bn(b)}) × ${_bn(c)} = ${_bn(inner)} × ${_bn(c)} = '
            '${_bn(answer)}।',
      );
      presentation = {
        'a': inner,
        'b': c,
        'op': '*',
        'expression': exprEn,
      };
    } else {
      // (a − b) + c  or a × (b + c)
      final a = rng.nextInt(level == 1 ? 10 : 20, level == 3 ? 80 : 40);
      final b = rng.nextInt(2, a - 1);
      final c = rng.nextInt(2, level == 1 ? 9 : 20);
      if (rng.nextBool()) {
        final inner = a - b;
        answer = inner + c;
        exprEn = '($a − $b) + $c';
        exprBn = '(${_bn(a)} − ${_bn(b)}) + ${_bn(c)}';
        hints = [
          const LocalizedText(
            en: 'Solve the brackets first.',
            bn: 'আগে বন্ধনী সমাধান করো।',
          ),
          LocalizedText(
            en: '$a − $b = $inner.',
            bn: '${_bn(a)} − ${_bn(b)} = ${_bn(inner)}।',
          ),
          LocalizedText(
            en: 'Then $inner + $c = ?',
            bn: 'তারপর ${_bn(inner)} + ${_bn(c)} = ?',
          ),
        ];
        explanation = LocalizedText(
          en: '($a − $b) + $c = $inner + $c = $answer.',
          bn: '(${_bn(a)} − ${_bn(b)}) + ${_bn(c)} = ${_bn(inner)} + ${_bn(c)} = '
              '${_bn(answer)}।',
        );
        presentation = {
          'a': inner,
          'b': c,
          'op': '+',
          'expression': exprEn,
        };
      } else {
        final inner = b + c;
        answer = a * inner;
        exprEn = '$a × ($b + $c)';
        exprBn = '${_bn(a)} × (${_bn(b)} + ${_bn(c)})';
        hints = [
          const LocalizedText(
            en: 'Brackets first, then multiply.',
            bn: 'আগে বন্ধনী, তারপর গুণ।',
          ),
          LocalizedText(
            en: '$b + $c = $inner.',
            bn: '${_bn(b)} + ${_bn(c)} = ${_bn(inner)}।',
          ),
          LocalizedText(
            en: 'Then $a × $inner = ?',
            bn: 'তারপর ${_bn(a)} × ${_bn(inner)} = ?',
          ),
        ];
        explanation = LocalizedText(
          en: '$a × ($b + $c) = $a × $inner = $answer.',
          bn: '${_bn(a)} × (${_bn(b)} + ${_bn(c)}) = ${_bn(a)} × ${_bn(inner)} = '
              '${_bn(answer)}।',
        );
        presentation = {
          'a': a,
          'b': inner,
          'op': '*',
          'expression': exprEn,
        };
      }
    }

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Find the value of $exprEn',
        bn: '$exprBn-এর মান কত?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: hints,
      explanation: explanation,
      presentation: presentation,
    );
  }
}

/// SYM.SENTENCES: choose the number sentence that matches a story.
class SymSentencesGenerator implements QuestionGenerator {
  const SymSentencesGenerator();

  @override
  String get id => 'SYM.SENTENCES';
  @override
  String get skillId => 'SYM.SENTENCES';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 181 + level);
    final opIndex = rng.nextInt(0, 3);
    late final int a, b, answer;
    late final String sentence;
    late final LocalizedText story;

    switch (opIndex) {
      case 0:
        a = rng.nextInt(level == 1 ? 10 : 20, level == 3 ? 120 : 60);
        b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 80 : 40);
        answer = a + b;
        sentence = '$a + $b = $answer';
        story = LocalizedText(
          en: 'Rahim has $a pencils and buys $b more. How many pencils '
              'altogether?',
          bn: 'রাহিমের ${_bn(a)}টি পেনসিল আছে এবং আরও ${_bn(b)}টি কিনল। মোট কতটি?',
        );
      case 1:
        b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 60 : 30);
        a = b + rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 80 : 40);
        answer = a - b;
        sentence = '$a − $b = $answer';
        story = LocalizedText(
          en: 'Fatema had $a taka and spent $b taka. How much is left?',
          bn: 'ফাতেমার ${_bn(a)} টাকা ছিল এবং ${_bn(b)} টাকা খরচ করল। কত বাকি?',
        );
      case 2:
        a = rng.nextInt(2, level == 1 ? 6 : 9);
        b = rng.nextInt(2, level == 1 ? 6 : 9);
        answer = a * b;
        sentence = '$a × $b = $answer';
        story = LocalizedText(
          en: 'There are $a rows of $b books. How many books in total?',
          bn: '${_bn(a)} সারিতে ${_bn(b)}টি করে বই। মোট কতটি বই?',
        );
      default:
        b = rng.nextInt(2, level == 1 ? 5 : 8);
        answer = rng.nextInt(2, level == 1 ? 6 : 10);
        a = b * answer;
        sentence = '$a ÷ $b = $answer';
        story = LocalizedText(
          en: '$a mangoes are shared equally among $b children. How many '
              'each?',
          bn: '${_bn(a)}টি আম ${_bn(b)} জন শিশুর মধ্যে সমান ভাগ। প্রত্যেকে কতটি?',
        );
    }

    final distractors = <String>{
      '$a + $b = ${a + b}',
      '$a − $b = ${(a - b).abs()}',
      '$a × $b = ${a * b}',
      if (b != 0 && a % b == 0) '$a ÷ $b = ${a ~/ b}',
      '$b + $a = ${a + b}',
    }..remove(sentence);
    while (distractors.length < 3) {
      distractors.add('$a + ${b + distractors.length + 1} = '
          '${a + b + distractors.length + 1}');
    }
    final choices = rng.shuffled([sentence, ...distractors.take(3)]);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '${story.en}\n\nWhich number sentence matches the story?',
        bn: '${story.bn}\n\nকোন গাণিতিক বাক্যটি গল্পের সাথে মেলে?',
      ),
      correctAnswer: sentence,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Find the operation the story needs, then check both numbers.',
          bn: 'গল্পে কোন প্রক্রিয়া লাগবে খুঁজে নাও, তারপর সংখ্যা দুটি যাচাই করো।',
        ),
        LocalizedText(
          en: 'The numbers in the story are $a and $b.',
          bn: 'গল্পের সংখ্যা ${_bn(a)} ও ${_bn(b)}।',
        ),
        LocalizedText(
          en: 'The matching sentence is $sentence.',
          bn: 'মিল থাকা বাক্যটি $sentence।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The story matches $sentence.',
        bn: 'গল্পটি $sentence-এর সাথে মেলে।',
      ),
      presentation: {
        'a': a,
        'b': b,
        'result': answer,
        'sentence': sentence,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final s in choices) LocalizedText(en: s, bn: s),
      ],
    );
  }
}

/// Chapter 6 guardian: mix of SYM skills.
class Chapter6GuardianGenerator implements QuestionGenerator {
  const Chapter6GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    SymOperationsGenerator(),
    SymComparisonGenerator(),
    SymBracketsGenerator(),
    SymSentencesGenerator(),
  ];

  @override
  String get id => 'SYM.GUARDIAN';
  @override
  String get skillId => 'SYM.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
