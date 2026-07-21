import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 2 — Addition and Subtraction (Sum Village, SRS 11.2).
///
/// All generators are deterministic for a given seed, respect Class Four
/// number ranges, and carry bilingual prompts/hints/worked solutions.
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

int _pow10(int e) {
  var v = 1;
  for (var i = 0; i < e; i++) {
    v *= 10;
  }
  return v;
}

List<int> _digits(int n, int width) =>
    List<int>.generate(width, (i) => (n ~/ _pow10(i)) % 10);

/// ADD.VERTICAL: column addition with no carrying at any place.
class AddVerticalGenerator implements QuestionGenerator {
  const AddVerticalGenerator();

  @override
  String get id => 'ADD.VERTICAL';
  @override
  String get skillId => 'ADD.VERTICAL';
  @override
  String get questionType => 'vertical_operation';

  static const _widths = {1: 2, 2: 3, 3: 4};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 67 + level);
    final width = _widths[level]!;
    var a = 0;
    var b = 0;
    for (var i = 0; i < width; i++) {
      final leading = i == width - 1;
      final da = rng.nextInt(leading ? 1 : 0, leading ? 8 : 9);
      final db = rng.nextInt(leading ? 1 : 0, 9 - da);
      a += da * _pow10(i);
      b += db * _pow10(i);
    }
    final answer = a + b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Add the numbers: $a + $b',
        bn: 'সংখ্যা দুটি যোগ করো: ${_bn(a)} + ${_bn(b)}',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Start from the ones place, on the right.',
            bn: 'ডান দিকের এককের ঘর থেকে শুরু করো।'),
        const LocalizedText(
            en: 'Add each column separately. No column goes over 9 here.',
            bn: 'প্রতিটি ঘর আলাদা করে যোগ করো। এখানে কোনো ঘরে ৯-এর বেশি হবে না।'),
        LocalizedText(
            en: 'The ones digit of the answer is ${answer % 10}.',
            bn: 'উত্তরের এককের অঙ্কটি ${_bn(answer % 10)}।'),
      ],
      explanation: LocalizedText(
        en: 'Adding column by column: $a + $b = $answer. No carrying was needed because every column sum is 9 or less.',
        bn: 'ঘরে ঘরে যোগ করলে: ${_bn(a)} + ${_bn(b)} = ${_bn(answer)}। কোনো হাতে রাখা লাগেনি, কারণ প্রতিটি ঘরের যোগফল ৯ বা তার কম।',
      ),
      presentation: {
        'operands': [a, b],
        'operator': '+'
      },
    );
  }
}

/// ADD.CARRYING: column addition with at least one carry.
class AddCarryingGenerator implements QuestionGenerator {
  const AddCarryingGenerator();

  @override
  String get id => 'ADD.CARRYING';
  @override
  String get skillId => 'ADD.CARRYING';
  @override
  String get questionType => 'vertical_operation';

  static const _ranges = {1: (10, 99), 2: (100, 999), 3: (1000, 9999)};

  static bool hasCarry(int a, int b) {
    final width = b.toString().length > a.toString().length
        ? b.toString().length
        : a.toString().length;
    final da = _digits(a, width);
    final db = _digits(b, width);
    var carry = 0;
    var found = false;
    for (var i = 0; i < width; i++) {
      final sum = da[i] + db[i] + carry;
      if (sum >= 10) {
        found = true;
        carry = 1;
      } else {
        carry = 0;
      }
    }
    return found;
  }

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 71 + level);
    final (min, max) = _ranges[level]!;
    var a = rng.nextInt(min, max);
    var b = rng.nextInt(min, max);
    // Deterministic re-draws until a carry exists (terminates quickly:
    // most random pairs carry; bounded fallback guarantees it).
    var guard = 0;
    while (!hasCarry(a, b) && guard < 50) {
      a = rng.nextInt(min, max);
      b = rng.nextInt(min, max);
      guard++;
    }
    if (!hasCarry(a, b)) {
      // Force a carry in the ones place, staying in range.
      a = a - (a % 10) + 7;
      b = b - (b % 10) + 8;
      if (a > max) a -= 10;
      if (b > max) b -= 10;
    }
    final answer = a + b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Add the numbers: $a + $b',
        bn: 'সংখ্যা দুটি যোগ করো: ${_bn(a)} + ${_bn(b)}',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Add the ones first. If a column makes 10 or more, carry 1 to the next column.',
            bn: 'আগে একক যোগ করো। কোনো ঘরে ১০ বা বেশি হলে পরের ঘরে ১ হাতে রাখো।'),
        LocalizedText(
            en: 'Ones: ${a % 10} + ${b % 10} = ${a % 10 + b % 10}.',
            bn: 'একক: ${_bn(a % 10)} + ${_bn(b % 10)} = ${_bn(a % 10 + b % 10)}।'),
        LocalizedText(
            en: 'The ones digit of the answer is ${answer % 10}, carry ${(a % 10 + b % 10) >= 10 ? 1 : 0}.',
            bn: 'উত্তরের এককের অঙ্ক ${_bn(answer % 10)}, হাতে রাখা ${_bn((a % 10 + b % 10) >= 10 ? 1 : 0)}।'),
      ],
      explanation: LocalizedText(
        en: '$a + $b = $answer. When a column sums to 10 or more, write the ones digit and carry 1 to the next column on the left.',
        bn: '${_bn(a)} + ${_bn(b)} = ${_bn(answer)}। কোনো ঘরের যোগফল ১০ বা বেশি হলে এককের অঙ্কটি লেখো এবং বাম পাশের ঘরে ১ হাতে রাখো।',
      ),
      presentation: {
        'operands': [a, b],
        'operator': '+'
      },
    );
  }
}

/// SUB.VERTICAL: column subtraction with no borrowing.
class SubVerticalGenerator implements QuestionGenerator {
  const SubVerticalGenerator();

  @override
  String get id => 'SUB.VERTICAL';
  @override
  String get skillId => 'SUB.VERTICAL';
  @override
  String get questionType => 'vertical_operation';

  static const _widths = {1: 2, 2: 3, 3: 4};

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 73 + level);
    final width = _widths[level]!;
    var a = 0;
    var b = 0;
    for (var i = 0; i < width; i++) {
      final leading = i == width - 1;
      final da = rng.nextInt(leading ? 2 : 0, 9);
      final db = rng.nextInt(leading ? 1 : 0, leading ? da - 1 : da);
      a += da * _pow10(i);
      b += db * _pow10(i);
    }
    final answer = a - b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Subtract: $a − $b',
        bn: 'বিয়োগ করো: ${_bn(a)} − ${_bn(b)}',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'Subtract column by column, starting from the ones.',
            bn: 'একক থেকে শুরু করে ঘরে ঘরে বিয়োগ করো।'),
        const LocalizedText(
            en: 'Every top digit here is big enough — no borrowing needed.',
            bn: 'এখানে উপরের প্রতিটি অঙ্ক যথেষ্ট বড় — ধার করা লাগবে না।'),
        LocalizedText(
            en: 'The ones digit of the answer is ${answer % 10}.',
            bn: 'উত্তরের এককের অঙ্কটি ${_bn(answer % 10)}।'),
      ],
      explanation: LocalizedText(
        en: '$a − $b = $answer. Each column subtracts directly because the top digit is never smaller than the bottom digit.',
        bn: '${_bn(a)} − ${_bn(b)} = ${_bn(answer)}। প্রতিটি ঘরে সরাসরি বিয়োগ হয়, কারণ উপরের অঙ্ক কখনো নিচের অঙ্কের চেয়ে ছোট নয়।',
      ),
      presentation: {
        'operands': [a, b],
        'operator': '-'
      },
    );
  }
}

/// SUB.BORROWING: column subtraction requiring at least one borrow.
class SubBorrowingGenerator implements QuestionGenerator {
  const SubBorrowingGenerator();

  @override
  String get id => 'SUB.BORROWING';
  @override
  String get skillId => 'SUB.BORROWING';
  @override
  String get questionType => 'vertical_operation';

  static const _ranges = {1: (21, 99), 2: (120, 999), 3: (1200, 9999)};

  static bool needsBorrow(int a, int b) {
    final width = a.toString().length;
    final da = _digits(a, width);
    final db = _digits(b, width);
    for (var i = 0; i < width; i++) {
      if (da[i] < db[i]) return true;
    }
    return false;
  }

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 79 + level);
    final (min, max) = _ranges[level]!;
    var a = rng.nextInt(min, max);
    var b = rng.nextInt(min ~/ 2, a - 1);
    var guard = 0;
    while (!needsBorrow(a, b) && guard < 50) {
      a = rng.nextInt(min, max);
      b = rng.nextInt(min ~/ 2, a - 1);
      guard++;
    }
    if (!needsBorrow(a, b)) {
      // Force a borrow in the ones place while keeping a > b.
      a = a - (a % 10) + 2;
      b = b - (b % 10) + 5;
      if (b >= a) b = a - 7;
    }
    final answer = a - b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Subtract: $a − $b',
        bn: 'বিয়োগ করো: ${_bn(a)} − ${_bn(b)}',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
            en: 'If a top digit is smaller, borrow 1 from the next column to the left.',
            bn: 'উপরের অঙ্ক ছোট হলে বাম পাশের ঘর থেকে ১ ধার করো।'),
        const LocalizedText(
            en: 'Borrowing turns the top digit into ten more than it was.',
            bn: 'ধার করলে উপরের অঙ্কটি আগের চেয়ে দশ বেশি হয়ে যায়।'),
        LocalizedText(
            en: 'The ones digit of the answer is ${answer % 10}.',
            bn: 'উত্তরের এককের অঙ্কটি ${_bn(answer % 10)}।'),
      ],
      explanation: LocalizedText(
        en: '$a − $b = $answer. Where the top digit was smaller, we borrowed 1 (worth ten) from the next place to the left. Check: $answer + $b = $a.',
        bn: '${_bn(a)} − ${_bn(b)} = ${_bn(answer)}। যেখানে উপরের অঙ্ক ছোট ছিল, সেখানে বাম পাশের স্থান থেকে ১ (দশের সমান) ধার করেছি। যাচাই: ${_bn(answer)} + ${_bn(b)} = ${_bn(a)}।',
      ),
      presentation: {
        'operands': [a, b],
        'operator': '-'
      },
    );
  }
}

/// AS.WORD_PROBLEMS: one-step addition/subtraction stories in Bangladeshi
/// contexts (mangoes, books, taka…). Same mathematics in both languages.
class AddSubWordProblemGenerator implements QuestionGenerator {
  const AddSubWordProblemGenerator();

  @override
  String get id => 'AS.WORD_PROBLEMS';
  @override
  String get skillId => 'AS.WORD_PROBLEMS';
  @override
  String get questionType => 'numeric_entry';

  static const _ranges = {1: (11, 99), 2: (110, 999), 3: (1100, 9999)};
  static const _names = [
    ('Rahim', 'রাহিম'),
    ('Fatema', 'ফাতেমা'),
    ('Karim', 'করিম'),
    ('Ayesha', 'আয়েশা'),
  ];
  static const _items = [
    ('mangoes', 'আম'),
    ('lychees', 'লিচু'),
    ('books', 'বই'),
    ('pens', 'কলম'),
    ('taka', 'টাকা'),
  ];

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 83 + level);
    final (min, max) = _ranges[level]!;
    final name = rng.pick(_names);
    final item = rng.pick(_items);
    final isAdd = rng.nextBool();
    final x = rng.nextInt(min, max);
    final y = isAdd ? rng.nextInt(min, max) : rng.nextInt(min ~/ 2, x - 1);
    final answer = isAdd ? x + y : x - y;

    final prompt = isAdd
        ? LocalizedText(
            en: '${name.$1} picked $x ${item.$1} in the morning and $y more in the afternoon. How many ${item.$1} in total?',
            bn: '${name.$2} সকালে ${_bn(x)}টি ${item.$2} এবং বিকেলে আরও ${_bn(y)}টি ${item.$2} সংগ্রহ করল। মোট কতটি ${item.$2} হলো?',
          )
        : LocalizedText(
            en: '${name.$1} had $x ${item.$1} and gave away $y. How many ${item.$1} are left?',
            bn: '${name.$2}-এর ${_bn(x)}টি ${item.$2} ছিল, ${_bn(y)}টি দিয়ে দিল। কতটি ${item.$2} বাকি রইল?',
          );

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: prompt,
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        isAdd
            ? const LocalizedText(
                en: '"In total" means the amounts are joined — add them.',
                bn: '"মোট" মানে পরিমাণগুলো একসাথে হয় — যোগ করো।')
            : const LocalizedText(
                en: '"Left" means some were removed — subtract.',
                bn: '"বাকি" মানে কিছু চলে গেছে — বিয়োগ করো।'),
        LocalizedText(
            en: 'Write it as a number sentence: $x ${isAdd ? '+' : '−'} $y = ?',
            bn: 'গাণিতিক বাক্যে লেখো: ${_bn(x)} ${isAdd ? '+' : '−'} ${_bn(y)} = ?'),
        const LocalizedText(
            en: 'Work column by column, starting from the ones.',
            bn: 'এককের ঘর থেকে শুরু করে ঘরে ঘরে হিসাব করো।'),
      ],
      explanation: LocalizedText(
        en: '$x ${isAdd ? '+' : '−'} $y = $answer ${item.$1}.',
        bn: '${_bn(x)} ${isAdd ? '+' : '−'} ${_bn(y)} = ${_bn(answer)}টি ${item.$2}।',
      ),
      presentation: {'a': x, 'b': y, 'op': isAdd ? '+' : '-'},
    );
  }
}

/// Chapter 2 guardian: deterministic mix of the five Sum Village skills.
class Chapter2GuardianGenerator implements QuestionGenerator {
  const Chapter2GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    AddVerticalGenerator(),
    AddCarryingGenerator(),
    SubVerticalGenerator(),
    SubBorrowingGenerator(),
    AddSubWordProblemGenerator(),
  ];

  @override
  String get id => 'ADD.GUARDIAN';
  @override
  String get skillId => 'ADD.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
