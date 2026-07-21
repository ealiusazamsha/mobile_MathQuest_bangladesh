import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 5 — Four Basic Operations (Operations Kingdom, SRS 11.5).
///
/// All generators are deterministic for a given seed, respect Class Four
/// number ranges, and carry bilingual prompts/hints/worked solutions.
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

enum _Op { add, sub, mul, div }

extension on _Op {
  String get symbol => switch (this) {
        _Op.add => '+',
        _Op.sub => '-',
        _Op.mul => '×',
        _Op.div => '÷',
      };

  String get enName => switch (this) {
        _Op.add => 'addition',
        _Op.sub => 'subtraction',
        _Op.mul => 'multiplication',
        _Op.div => 'division',
      };

  String get bnName => switch (this) {
        _Op.add => 'যোগ',
        _Op.sub => 'বিয়োগ',
        _Op.mul => 'গুণ',
        _Op.div => 'ভাগ',
      };

  String get skillToken => switch (this) {
        _Op.add => 'ADD',
        _Op.sub => 'SUB',
        _Op.mul => 'MUL',
        _Op.div => 'DIV',
      };
}

/// Builds a story that uniquely implies [correct] among the four operations.
({LocalizedText prompt, int a, int b, _Op op, int answer}) _storyForOp(
  SeededRandom rng,
  _Op op,
  int level,
) {
  switch (op) {
    case _Op.add:
      final a = rng.nextInt(level == 1 ? 10 : 20, level == 3 ? 400 : 120);
      final b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 300 : 90);
      final names =
          rng.nextInt(0, 1) == 0 ? ('Rahim', 'রাহিম') : ('Fatema', 'ফাতেমা');
      return (
        prompt: LocalizedText(
          en: '${names.$1} has $a mangoes and buys $b more. How many mangoes '
              'does ${names.$1} have now?',
          bn: '${names.$2}-এর ${_bn(a)}টি আম আছে এবং আরও ${_bn(b)}টি কিনল। '
              'এখন মোট কতটি আম?',
        ),
        a: a,
        b: b,
        op: op,
        answer: a + b,
      );
    case _Op.sub:
      final b = rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 200 : 80);
      final a = b + rng.nextInt(level == 1 ? 5 : 10, level == 3 ? 250 : 90);
      final names =
          rng.nextInt(0, 1) == 0 ? ('Karim', 'করিম') : ('Ayesha', 'আয়েশা');
      return (
        prompt: LocalizedText(
          en: '${names.$1} had $a taka and spent $b taka at the market. '
              'How much money is left?',
          bn: '${names.$2}-এর ${_bn(a)} টাকা ছিল এবং বাজারে ${_bn(b)} টাকা খরচ '
              'করল। কত টাকা বাকি?',
        ),
        a: a,
        b: b,
        op: op,
        answer: a - b,
      );
    case _Op.mul:
      final a = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 9 : 12));
      final b = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 9 : 15));
      return (
        prompt: LocalizedText(
          en: 'A school shop packs $a pens in each box. How many pens are in '
              '$b boxes?',
          bn: 'বিদ্যালয়ের দোকানে প্রতি বাক্সে ${_bn(a)}টি কলম থাকে। ${_bn(b)}টি '
              'বাক্সে মোট কতটি কলম?',
        ),
        a: a,
        b: b,
        op: op,
        answer: a * b,
      );
    case _Op.div:
      final b = rng.nextInt(2, level == 1 ? 5 : 9);
      final answer = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 12 : 20));
      final a = b * answer;
      return (
        prompt: LocalizedText(
          en: '$a lychees are shared equally among $b children. How many '
              'lychees does each child get?',
          bn: '${_bn(a)}টি লিচু ${_bn(b)} জন শিশুর মধ্যে সমান ভাগ করা হলো। '
              'প্রত্যেকে কতটি লিচু পাবে?',
        ),
        a: a,
        b: b,
        op: op,
        answer: answer,
      );
  }
}

/// OPS.SELECT_OPERATION: choose which of the four operations a story needs.
class OpsSelectOperationGenerator implements QuestionGenerator {
  const OpsSelectOperationGenerator();

  @override
  String get id => 'OPS.SELECT_OPERATION';
  @override
  String get skillId => 'OPS.SELECT_OPERATION';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 149 + level);
    final ops = rng.shuffled(_Op.values);
    final correct = ops.first;
    final story = _storyForOp(rng, correct, level);
    final choices = rng.shuffled(_Op.values);
    final choiceValues = choices.map((o) => o.skillToken).toList();
    final localized = [
      for (final o in choices) LocalizedText(en: o.enName, bn: o.bnName),
    ];

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '${story.prompt.en}\n\nWhich operation do you need?',
        bn: '${story.prompt.bn}\n\nকোন প্রক্রিয়াটি লাগবে?',
      ),
      correctAnswer: correct.skillToken,
      choices: choiceValues,
      hints: [
        const LocalizedText(
          en: 'Look for clue words: altogether, left, each group, share equally.',
          bn: 'সূত্র শব্দ খোঁজো: মোট, বাকি, প্রতি দল, সমান ভাগ।',
        ),
        LocalizedText(
          en: 'The numbers in the story are ${story.a} and ${story.b}.',
          bn: 'গল্পের সংখ্যা দুটি ${_bn(story.a)} ও ${_bn(story.b)}।',
        ),
        LocalizedText(
          en: 'This story needs ${correct.enName}.',
          bn: 'এই গল্পে ${correct.bnName} লাগবে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The clue words point to ${correct.enName}: '
            '${story.a} ${correct.symbol} ${story.b} = ${story.answer}.',
        bn: 'সূত্র শব্দগুলো ${correct.bnName}-এর দিকে ইঙ্গিত করে: '
            '${_bn(story.a)} ${correct.symbol} ${_bn(story.b)} = '
            '${_bn(story.answer)}।',
      ),
      presentation: {
        'a': story.a,
        'b': story.b,
        'op': correct.symbol,
        'operation': correct.skillToken,
        'choiceValues': choiceValues,
      },
      localizedChoices: localized,
    );
  }
}

/// OPS.ONE_STEP: one-step word problems across the four operations.
class OpsOneStepGenerator implements QuestionGenerator {
  const OpsOneStepGenerator();

  @override
  String get id => 'OPS.ONE_STEP';
  @override
  String get skillId => 'OPS.ONE_STEP';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 151 + level);
    final op = _Op.values[rng.nextInt(0, 3)];
    final story = _storyForOp(rng, op, level);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: story.prompt,
      correctAnswer: story.answer.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Decide the operation first. Clue words point to ${op.enName}.',
          bn: 'আগে প্রক্রিয়া ঠিক করো। সূত্র শব্দ ${op.bnName}-এর দিকে ইঙ্গিত করে।',
        ),
        LocalizedText(
          en: 'Number sentence: ${story.a} ${op.symbol} ${story.b} = ?',
          bn: 'গাণিতিক বাক্য: ${_bn(story.a)} ${op.symbol} ${_bn(story.b)} = ?',
        ),
        LocalizedText(
          en: 'Compute carefully. The ones digit of the answer is '
              '${story.answer % 10}.',
          bn: 'হিসাব সাবধানে করো। উত্তরের এককের অঙ্ক ${_bn(story.answer % 10)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '${story.a} ${op.symbol} ${story.b} = ${story.answer}.',
        bn: '${_bn(story.a)} ${op.symbol} ${_bn(story.b)} = '
            '${_bn(story.answer)}।',
      ),
      presentation: {
        'a': story.a,
        'b': story.b,
        'op': switch (op) {
          _Op.add => '+',
          _Op.sub => '-',
          _Op.mul => '*',
          _Op.div => '/',
        },
        'operation': op.skillToken,
      },
    );
  }
}

/// OPS.MULTI_STEP: two-step stories that need two operations in order.
class OpsMultiStepGenerator implements QuestionGenerator {
  const OpsMultiStepGenerator();

  @override
  String get id => 'OPS.MULTI_STEP';
  @override
  String get skillId => 'OPS.MULTI_STEP';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 157 + level);
    final variant = rng.nextInt(0, 2);

    late final int answer;
    late final LocalizedText prompt;
    late final LocalizedText explanation;
    late final List<LocalizedText> hints;
    late final Map<String, Object> presentation;

    switch (variant) {
      case 0:
        // (a + b) - c
        final a = rng.nextInt(level == 1 ? 20 : 40, level == 3 ? 300 : 120);
        final b = rng.nextInt(level == 1 ? 10 : 20, level == 3 ? 200 : 80);
        final sum = a + b;
        final c = rng.nextInt(level == 1 ? 5 : 10, sum - 1);
        answer = sum - c;
        prompt = LocalizedText(
          en: 'Fatema bought $a mangoes in the morning and $b more in the '
              'afternoon. She gave $c mangoes to her neighbours. How many '
              'mangoes does she have left?',
          bn: 'ফাতেমা সকালে ${_bn(a)}টি আম কিনল এবং বিকেলে আরও ${_bn(b)}টি। '
              'প্রতিবেশীদের ${_bn(c)}টি দিয়ে দিল। তার কাছে কতটি আম বাকি?',
        );
        hints = [
          const LocalizedText(
            en: 'First find the total bought, then subtract what was given away.',
            bn: 'আগে মোট কেনা আম খুঁজে নাও, তারপর যা দেওয়া হয়েছে তা বিয়োগ করো।',
          ),
          LocalizedText(
            en: 'Step 1: $a + $b = $sum.',
            bn: 'ধাপ ১: ${_bn(a)} + ${_bn(b)} = ${_bn(sum)}।',
          ),
          LocalizedText(
            en: 'Step 2: $sum − $c = ?',
            bn: 'ধাপ ২: ${_bn(sum)} − ${_bn(c)} = ?',
          ),
        ];
        explanation = LocalizedText(
          en: '$a + $b = $sum, then $sum − $c = $answer mangoes left.',
          bn: '${_bn(a)} + ${_bn(b)} = ${_bn(sum)}, তারপর ${_bn(sum)} − '
              '${_bn(c)} = ${_bn(answer)}টি আম বাকি।',
        );
        presentation = {
          'steps': [
            {'a': a, 'b': b, 'op': '+', 'result': sum},
            {'a': sum, 'b': c, 'op': '-', 'result': answer},
          ],
          'a': a,
          'b': b,
          'c': c,
        };
      case 1:
        // (a * b) + c
        final a = rng.nextInt(2, level == 1 ? 6 : 9);
        final b = rng.nextInt(2, level == 1 ? 6 : (level == 2 ? 9 : 12));
        final product = a * b;
        final c = rng.nextInt(level == 1 ? 2 : 5, level == 3 ? 80 : 30);
        answer = product + c;
        prompt = LocalizedText(
          en: 'Karim packs $a books into each of $b boxes, then finds $c more '
              'books on a shelf. How many books are there altogether?',
          bn: 'করিম প্রতিটি ${_bn(b)}টি বাক্সে ${_bn(a)}টি করে বই রাখে, তারপর '
              'তাকে ${_bn(c)}টি বই আরও পায়। মোট কতটি বই?',
        );
        hints = [
          const LocalizedText(
            en: 'Multiply the equal groups first, then add the extras.',
            bn: 'আগে সমান দলগুলো গুণ করো, তারপর বাড়তিগুলো যোগ করো।',
          ),
          LocalizedText(
            en: 'Step 1: $a × $b = $product.',
            bn: 'ধাপ ১: ${_bn(a)} × ${_bn(b)} = ${_bn(product)}।',
          ),
          LocalizedText(
            en: 'Step 2: $product + $c = ?',
            bn: 'ধাপ ২: ${_bn(product)} + ${_bn(c)} = ?',
          ),
        ];
        explanation = LocalizedText(
          en: '$a × $b = $product, then $product + $c = $answer books.',
          bn: '${_bn(a)} × ${_bn(b)} = ${_bn(product)}, তারপর ${_bn(product)} + '
              '${_bn(c)} = ${_bn(answer)}টি বই।',
        );
        presentation = {
          'steps': [
            {'a': a, 'b': b, 'op': '*', 'result': product},
            {'a': product, 'b': c, 'op': '+', 'result': answer},
          ],
          'a': a,
          'b': b,
          'c': c,
        };
      default:
        // (a * b) / b style avoid; use a*b then share: (groups * each) / people
        final groups = rng.nextInt(2, level == 1 ? 5 : 8);
        final each = rng.nextInt(2, level == 1 ? 5 : 9);
        final total = groups * each;
        final people = rng.nextInt(2, level == 1 ? 4 : 6);
        // Ensure exact division of total by people.
        final adjustedTotal = (total ~/ people) * people;
        final packs = adjustedTotal ~/ each;
        final finalTotal = packs * each;
        answer = finalTotal ~/ people;
        prompt = LocalizedText(
          en: 'Ayesha fills $packs bags with $each lychees each. She shares '
              'all the lychees equally among $people friends. How many '
              'lychees does each friend get?',
          bn: 'আয়েশা ${_bn(packs)}টি ব্যাগে ${_bn(each)}টি করে লিচু ভরল। সব '
              'লিচু ${_bn(people)} বন্ধুর মধ্যে সমান ভাগ করল। প্রত্যেকে কতটি '
              'পাবে?',
        );
        hints = [
          const LocalizedText(
            en: 'First find the total lychees, then divide among friends.',
            bn: 'আগে মোট লিচু খুঁজে নাও, তারপর বন্ধুদের মধ্যে ভাগ করো।',
          ),
          LocalizedText(
            en: 'Step 1: $packs × $each = $finalTotal.',
            bn: 'ধাপ ১: ${_bn(packs)} × ${_bn(each)} = ${_bn(finalTotal)}।',
          ),
          LocalizedText(
            en: 'Step 2: $finalTotal ÷ $people = ?',
            bn: 'ধাপ ২: ${_bn(finalTotal)} ÷ ${_bn(people)} = ?',
          ),
        ];
        explanation = LocalizedText(
          en: '$packs × $each = $finalTotal, then $finalTotal ÷ $people = '
              '$answer each.',
          bn: '${_bn(packs)} × ${_bn(each)} = ${_bn(finalTotal)}, তারপর '
              '${_bn(finalTotal)} ÷ ${_bn(people)} = প্রত্যেকে ${_bn(answer)}।',
        );
        presentation = {
          'steps': [
            {'a': packs, 'b': each, 'op': '*', 'result': finalTotal},
            {'a': finalTotal, 'b': people, 'op': '/', 'result': answer},
          ],
          'a': packs,
          'b': each,
          'c': people,
        };
    }

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: prompt,
      correctAnswer: answer.toString(),
      choices: const [],
      hints: hints,
      explanation: explanation,
      presentation: presentation,
    );
  }
}

/// OPS.REASONABLENESS: estimate which answer is sensible for a story.
class OpsReasonablenessGenerator implements QuestionGenerator {
  const OpsReasonablenessGenerator();

  @override
  String get id => 'OPS.REASONABLENESS';
  @override
  String get skillId => 'OPS.REASONABLENESS';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 163 + level);
    final op = [_Op.add, _Op.sub, _Op.mul][rng.nextInt(0, 2)];
    final story = _storyForOp(rng, op, level);
    final exact = story.answer;

    // Round operands for a friendly estimate band.
    final estimate = switch (op) {
      _Op.add => _round10(story.a) + _round10(story.b),
      _Op.sub => _round10(story.a) - _round10(story.b),
      _Op.mul => _round10(story.a) * _round10(story.b),
      _Op.div => exact,
    };

    final distractors = <int>{
      estimate * 10 + 3,
      (estimate ~/ 10).clamp(0, 99999),
      exact + rng.nextInt(40, 120),
      (exact - rng.nextInt(30, 90)).clamp(0, 99999),
    }..remove(exact);
    while (distractors.length < 3) {
      distractors.add(exact + distractors.length * 17 + 5);
    }

    final options = rng.shuffled([exact, ...distractors.take(3)]);
    final choiceValues = options.map((n) => n.toString()).toList();

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: '${story.prompt.en}\n\nWhich answer is reasonable?',
        bn: '${story.prompt.bn}\n\nকোন উত্তরটি যুক্তিসংগত?',
      ),
      correctAnswer: exact.toString(),
      choices: choiceValues,
      hints: [
        LocalizedText(
          en: 'Estimate with rounded numbers near ${story.a} and ${story.b}.',
          bn: '${_bn(story.a)} ও ${_bn(story.b)}-এর কাছাকাছি সংখ্যা দিয়ে আনুমানিক হিসাব করো।',
        ),
        LocalizedText(
          en: 'A sensible estimate is about $estimate.',
          bn: 'একটি যুক্তিসংগত আনুমানিক মান প্রায় ${_bn(estimate)}।',
        ),
        const LocalizedText(
          en: 'Reject answers that are ten times too big or far too small.',
          bn: 'দশ গুণ বড় বা অনেক ছোট উত্তর বাদ দাও।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Exact work: ${story.a} ${op.symbol} ${story.b} = $exact. '
            'About $estimate is a fair estimate, so $exact is reasonable.',
        bn: 'সঠিক হিসাব: ${_bn(story.a)} ${op.symbol} ${_bn(story.b)} = '
            '${_bn(exact)}। প্রায় ${_bn(estimate)} একটি ভালো আনুমানিক মান, '
            'তাই ${_bn(exact)} যুক্তিসংগত।',
      ),
      presentation: {
        'a': story.a,
        'b': story.b,
        'op': op.symbol,
        'estimate': estimate,
        'choiceValues': choiceValues,
      },
      localizedChoices: [
        for (final n in options) LocalizedText(en: n.toString(), bn: _bn(n)),
      ],
    );
  }

  static int _round10(int n) {
    if (n < 10) return n;
    return ((n + 5) ~/ 10) * 10;
  }
}

/// Chapter 5 guardian: deterministic mix of the four OPS skills.
class Chapter5GuardianGenerator implements QuestionGenerator {
  const Chapter5GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    OpsSelectOperationGenerator(),
    OpsOneStepGenerator(),
    OpsMultiStepGenerator(),
    OpsReasonablenessGenerator(),
  ];

  @override
  String get id => 'OPS.GUARDIAN';
  @override
  String get skillId => 'OPS.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
