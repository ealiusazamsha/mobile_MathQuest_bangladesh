import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 9 — Decimals (Decimal Market, SRS 11.9).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// Formats a value stored in hundredths (e.g. 325 → "3.25", 30 → "0.3").
String _fmtHundredths(int hundredths) {
  final sign = hundredths < 0 ? '-' : '';
  final h = hundredths.abs();
  final whole = h ~/ 100;
  final frac = h % 100;
  if (frac == 0) return '$sign$whole';
  if (frac % 10 == 0) return '$sign$whole.${frac ~/ 10}';
  return '$sign$whole.${frac.toString().padLeft(2, '0')}';
}

String _fmtHundredthsBn(int hundredths) => _bn(_fmtHundredths(hundredths));

/// DEC.NOTATION: match a decimal with its place-value reading / fraction form.
class DecNotationGenerator implements QuestionGenerator {
  const DecNotationGenerator();

  @override
  String get id => 'DEC.NOTATION';
  @override
  String get skillId => 'DEC.NOTATION';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 211 + level);
    final tenthsOnly = level == 1 || (level == 2 && rng.nextBool());
    final whole = rng.nextInt(0, level == 1 ? 5 : 9);
    final tenths = rng.nextInt(1, 9);
    final hundredths = tenthsOnly ? 0 : rng.nextInt(1, 9);
    final value = whole * 100 + tenths * 10 + hundredths;
    final decimal = _fmtHundredths(value);

    if (rng.nextBool()) {
      // Decimal → fraction reading.
      final correct =
          tenthsOnly ? '$tenths/10' : '${tenths * 10 + hundredths}/100';
      final distractors = <String>[
        if (tenthsOnly) ...[
          '$tenths/100',
          '${tenths + 1}/10',
          '$whole/$tenths',
        ] else ...[
          '${tenths * 10 + hundredths}/10',
          '$tenths/10',
          '${tenths * 10 + hundredths + 1}/100',
        ],
      ]..removeWhere((d) => d == correct);
      while (distractors.length < 3) {
        distractors.add('${rng.nextInt(1, 99)}/100');
      }
      final choices = rng.shuffled([correct, ...distractors.take(3)]);
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'In Decimal Market, a price tag shows $decimal. '
              'Which fraction matches the decimal part?',
          bn: 'দশমিক বাজারে একটি দামের ট্যাগে লেখা ${_fmtHundredthsBn(value)}। '
              'দশমিক অংশের সাথে কোন ভগ্নাংশ মিলে?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          LocalizedText(
            en: 'Look at the digits after the decimal point in $decimal.',
            bn: '${_fmtHundredthsBn(value)}-এ দশমিকের পরের অঙ্কগুলো দেখো।',
          ),
          LocalizedText(
            en: tenthsOnly
                ? 'One digit after the point means tenths (over 10).'
                : 'Two digits after the point means hundredths (over 100).',
            bn: tenthsOnly
                ? 'দশমিকের পর এক অঙ্ক মানে দশমাংশ (হর ১০)।'
                : 'দশমিকের পর দুই অঙ্ক মানে শতাংশ (হর ১০০)।',
          ),
          LocalizedText(
            en: 'The matching fraction is $correct.',
            bn: 'মিল থাকা ভগ্নাংশ ${_bn(correct)}।',
          ),
        ],
        explanation: LocalizedText(
          en: '$decimal has decimal part equal to $correct.',
          bn: '${_fmtHundredthsBn(value)}-এর দশমিক অংশ ${_bn(correct)}-এর সমান।',
        ),
        presentation: {
          'valueHundredths': value,
          'decimal': decimal,
          'choiceValues': choices,
          'mode': 'to_fraction',
        },
        localizedChoices: [
          for (final c in choices) LocalizedText(en: c, bn: _bn(c)),
        ],
      );
    }

    // Place-value reading → decimal.
    final correct = decimal;
    final distractors = <String>[
      if (tenthsOnly) ...[
        _fmtHundredths(whole * 100 + (tenths == 1 ? 2 : 1) * 10),
        _fmtHundredths(whole * 100 + tenths),
        _fmtHundredths((whole + 1) * 100 + tenths * 10),
      ] else ...[
        _fmtHundredths(whole * 100 + hundredths * 10 + tenths),
        _fmtHundredths(whole * 100 + tenths * 10),
        _fmtHundredths(whole * 100 + (tenths * 10 + hundredths + 1) % 100),
      ],
    ]..removeWhere((d) => d == correct);
    while (distractors.length < 3) {
      distractors.add(_fmtHundredths(value + distractors.length + 1));
    }
    final choices = rng.shuffled([correct, ...distractors.take(3)]);
    final prompt = tenthsOnly
        ? LocalizedText(
            en: 'Which decimal shows $whole ones and $tenths tenths?',
            bn: 'কোন দশমিক সংখ্যাটি ${_bn(whole)} একক ও '
                '${_bn(tenths)} দশমাংশ দেখায়?',
          )
        : LocalizedText(
            en: 'Which decimal shows $whole ones, $tenths tenths and '
                '$hundredths hundredths?',
            bn: 'কোন দশমিক সংখ্যাটি ${_bn(whole)} একক, ${_bn(tenths)} দশমাংশ ও '
                '${_bn(hundredths)} শতাংশ দেখায়?',
          );
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: prompt,
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Ones go left of the point; tenths then hundredths go right.',
          bn: 'একক দশমিকের বামে; ডানে আগে দশমাংশ, তারপর শতাংশ।',
        ),
        LocalizedText(
          en: 'Write the ones digit $whole, then the fractional digits.',
          bn: 'আগে এককের অঙ্ক ${_bn(whole)} লেখো, তারপর দশমিক অংশের অঙ্ক।',
        ),
        LocalizedText(
          en: 'The decimal is $correct.',
          bn: 'দশমিক সংখ্যাটি ${_bn(correct)}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Place by place, the number is $correct.',
        bn: 'স্থান ধরে ধরে সংখ্যাটি ${_bn(correct)}।',
      ),
      presentation: {
        'valueHundredths': value,
        'decimal': decimal,
        'choiceValues': choices,
        'mode': 'to_decimal',
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: _bn(c)),
      ],
    );
  }
}

/// DEC.TENTHS_HUNDREDTHS: name the digit in the tenths or hundredths place.
class DecTenthsHundredthsGenerator implements QuestionGenerator {
  const DecTenthsHundredthsGenerator();

  @override
  String get id => 'DEC.TENTHS_HUNDREDTHS';
  @override
  String get skillId => 'DEC.TENTHS_HUNDREDTHS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 223 + level);
    final whole = rng.nextInt(1, level == 1 ? 9 : 20);
    final tenths = rng.nextInt(0, 9);
    final hundredths = level == 1 ? 0 : rng.nextInt(0, 9);
    // Avoid a useless all-zero fractional part.
    final t = (tenths == 0 && hundredths == 0) ? rng.nextInt(1, 9) : tenths;
    final h = level == 1 ? 0 : ((t == 0 && hundredths == 0) ? 1 : hundredths);
    final value = whole * 100 + t * 10 + h;
    final decimal = _fmtHundredths(value);
    final askTenths = level == 1 || h == 0 || rng.nextBool();
    final answer = askTenths ? t : h;
    final placeEn = askTenths ? 'tenths' : 'hundredths';
    final placeBn = askTenths ? 'দশমাংশ' : 'শতাংশ';

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'At the market scale, the reading is $decimal. '
            'What digit is in the $placeEn place?',
        bn: 'বাজারের দাঁড়িপাল্লায় পাঠ ${_fmtHundredthsBn(value)}। '
            '$placeBn-এর ঘরে কোন অঙ্ক?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Write $decimal and look just after the decimal point.',
          bn: '${_fmtHundredthsBn(value)} লেখো এবং দশমিক বিন্দুর ঠিক পরের দিকে দেখো।',
        ),
        LocalizedText(
          en: askTenths
              ? 'The first digit after the point is the tenths digit.'
              : 'The second digit after the point is the hundredths digit.',
          bn: askTenths
              ? 'দশমিকের পরের প্রথম অঙ্কটি দশমাংশের অঙ্ক।'
              : 'দশমিকের পরের দ্বিতীয় অঙ্কটি শতাংশের অঙ্ক।',
        ),
        LocalizedText(
          en: 'The $placeEn digit is $answer.',
          bn: '$placeBn-এর অঙ্ক ${_bn(answer)}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'In $decimal the $placeEn digit is $answer.',
        bn: '${_fmtHundredthsBn(value)}-এ $placeBn-এর অঙ্ক ${_bn(answer)}।',
      ),
      presentation: {
        'valueHundredths': value,
        'decimal': decimal,
        'place': askTenths ? 'tenths' : 'hundredths',
        'digit': answer,
      },
    );
  }
}

/// DEC.COMPARE: compare two decimals with <, >, =.
/// presentation a/b store hundredths so property tests stay integer-based.
class DecCompareGenerator implements QuestionGenerator {
  const DecCompareGenerator();

  @override
  String get id => 'DEC.COMPARE';
  @override
  String get skillId => 'DEC.COMPARE';
  @override
  String get questionType => 'choose_comparison';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 227 + level);
    final maxH = level == 1 ? 99 : (level == 2 ? 999 : 2999);
    final a = rng.nextInt(level == 1 ? 1 : 10, maxH);
    late int b;
    final mode = rng.nextInt(0, 9);
    if (mode == 0) {
      b = a;
    } else if (mode <= 5) {
      // Same whole part, differ in fractional digits.
      final whole = a ~/ 100;
      final frac = a % 100;
      final delta = rng.nextInt(1, level == 1 ? 9 : 20);
      var otherFrac = (frac + delta) % (level == 1 ? 10 : 100);
      if (level == 1) otherFrac = (otherFrac == 0 ? 1 : otherFrac) * 10;
      if (otherFrac == frac) otherFrac = (frac + 1) % 100;
      b = whole * 100 + otherFrac;
    } else {
      b = rng.nextInt(level == 1 ? 1 : 10, maxH);
    }
    final answer = a < b ? '<' : (a > b ? '>' : '=');
    final aDec = _fmtHundredths(a);
    final bDec = _fmtHundredths(b);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Compare the market weights:\n$aDec  ▢  $bDec',
        bn: 'বাজারের ওজন দুটি তুলনা করো:\n${_bn(aDec)}  ▢  ${_bn(bDec)}',
      ),
      correctAnswer: answer,
      choices: const ['<', '>', '='],
      hints: [
        const LocalizedText(
          en: 'Compare the whole-number parts first.',
          bn: 'আগে পূর্ণসংখ্যা অংশ তুলনা করো।',
        ),
        const LocalizedText(
          en: 'If those match, compare tenths, then hundredths.',
          bn: 'সেগুলো সমান হলে দশমাংশ, তারপর শতাংশ তুলনা করো।',
        ),
        LocalizedText(
          en: '$aDec $answer $bDec.',
          bn: '${_bn(aDec)} $answer ${_bn(bDec)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$aDec $answer $bDec when lined up by place value.',
        bn: 'স্থানীয় মান অনুসারে সাজালে ${_bn(aDec)} $answer ${_bn(bDec)}।',
      ),
      presentation: {
        'a': a,
        'b': b,
        'aDecimal': aDec,
        'bDecimal': bDec,
      },
    );
  }
}

/// DEC.ADD_SUB: add or subtract decimals (choose the correct result).
class DecAddSubGenerator implements QuestionGenerator {
  const DecAddSubGenerator();

  @override
  String get id => 'DEC.ADD_SUB';
  @override
  String get skillId => 'DEC.ADD_SUB';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 229 + level);
    final maxH = level == 1 ? 50 : (level == 2 ? 200 : 500);
    final step = level == 1 ? 10 : 1; // tenths-only at level 1
    var x = rng.nextInt(1, maxH ~/ step) * step;
    var y = rng.nextInt(1, maxH ~/ step) * step;
    final add = rng.nextBool();
    if (!add && x < y) {
      final t = x;
      x = y;
      y = t;
    }
    final result = add ? x + y : x - y;
    final correct = _fmtHundredths(result);
    final distractors = <String>{
      _fmtHundredths(result + step),
      _fmtHundredths((result - step).clamp(0, 99999)),
      _fmtHundredths(add ? (x - y).abs() : x + y),
      _fmtHundredths(x + y + (add ? step : 0)),
    }..remove(correct);
    while (distractors.length < 3) {
      distractors
          .add(_fmtHundredths(result + distractors.length * step + step));
    }
    final choices = rng.shuffled([correct, ...distractors.take(3)]);
    final op = add ? '+' : '−';
    final xDec = _fmtHundredths(x);
    final yDec = _fmtHundredths(y);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A stall adds prices on one slate:\n$xDec $op $yDec = ?',
        bn: 'একটি দোকান স্লেটে দাম হিসাব করে:\n'
            '${_bn(xDec)} $op ${_bn(yDec)} = ?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Line up the decimal points before you add or subtract.',
          bn: 'যোগ বা বিয়োগের আগে দশমিক বিন্দু এক লাইনে রাখো।',
        ),
        const LocalizedText(
          en: 'Work place by place: hundredths, then tenths, then ones.',
          bn: 'ঘর ধরে হিসাব করো: শতাংশ, তারপর দশমাংশ, তারপর একক।',
        ),
        LocalizedText(
          en: 'The result is $correct.',
          bn: 'ফল ${_bn(correct)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$xDec $op $yDec = $correct.',
        bn: '${_bn(xDec)} $op ${_bn(yDec)} = ${_bn(correct)}।',
      ),
      presentation: {
        'xHundredths': x,
        'yHundredths': y,
        'resultHundredths': result,
        'op': add ? '+' : '-',
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: _bn(c)),
      ],
    );
  }
}

/// DEC.MONEY: taka / poisha word problems (answers in whole taka or poisha).
class DecMoneyGenerator implements QuestionGenerator {
  const DecMoneyGenerator();

  @override
  String get id => 'DEC.MONEY';
  @override
  String get skillId => 'DEC.MONEY';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 233 + level);
    final mode = rng.nextInt(0, 2);

    if (mode == 0) {
      // Convert taka.poisha → poisha.
      final taka = rng.nextInt(1, level == 1 ? 20 : (level == 2 ? 50 : 99));
      final poisha = level == 1 ? rng.nextInt(1, 9) * 10 : rng.nextInt(1, 99);
      final totalPoisha = taka * 100 + poisha;
      final label = _fmtHundredths(totalPoisha);
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Fatema pays ৳$label for lychees. '
              'How many poisha is that in total?',
          bn: 'ফাতেমা লিচুর জন্য ৳${_bn(label)} দেয়। '
              'মোট কত পয়সা?',
        ),
        correctAnswer: totalPoisha.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: '1 taka = 100 poisha.',
            bn: '১ টাকা = ১০০ পয়সা।',
          ),
          LocalizedText(
            en: 'Convert: $taka taka = ${taka * 100} poisha, then add $poisha.',
            bn: 'বদলাও: ${_bn(taka)} টাকা = ${_bn(taka * 100)} পয়সা, '
                'তারপর ${_bn(poisha)} যোগ করো।',
          ),
          LocalizedText(
            en: 'Total = $totalPoisha poisha.',
            bn: 'মোট = ${_bn(totalPoisha)} পয়সা।',
          ),
        ],
        explanation: LocalizedText(
          en: '৳$label = $taka × 100 + $poisha = $totalPoisha poisha.',
          bn: '৳${_bn(label)} = ${_bn(taka)} × ১০০ + ${_bn(poisha)} = '
              '${_bn(totalPoisha)} পয়সা।',
        ),
        presentation: {
          'mode': 'to_poisha',
          'taka': taka,
          'poisha': poisha,
          'totalPoisha': totalPoisha,
        },
      );
    }

    if (mode == 1) {
      // Add two prices; answer in poisha.
      final a = rng.nextInt(50, level == 1 ? 500 : 2000);
      final b = rng.nextInt(50, level == 1 ? 500 : 2000);
      final sum = a + b;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Karim buys mangoes for ৳${_fmtHundredths(a)} and '
              'a notebook for ৳${_fmtHundredths(b)}. '
              'What is the total in poisha?',
          bn: 'করিম আম কেনে ৳${_fmtHundredthsBn(a)} টাকায় এবং '
              'একটি খাতা ৳${_fmtHundredthsBn(b)} টাকায়। '
              'মোট কত পয়সা?',
        ),
        correctAnswer: sum.toString(),
        choices: const [],
        hints: [
          LocalizedText(
            en: 'First write both amounts in poisha: $a and $b.',
            bn: 'আগে দুটি দাম পয়সায় লেখো: ${_bn(a)} ও ${_bn(b)}।',
          ),
          const LocalizedText(
            en: 'Add the poisha amounts.',
            bn: 'পয়সার পরিমাণ দুটি যোগ করো।',
          ),
          LocalizedText(
            en: 'Total = $sum poisha.',
            bn: 'মোট = ${_bn(sum)} পয়সা।',
          ),
        ],
        explanation: LocalizedText(
          en: '৳${_fmtHundredths(a)} + ৳${_fmtHundredths(b)} = '
              '৳${_fmtHundredths(sum)} = $sum poisha.',
          bn: '৳${_fmtHundredthsBn(a)} + ৳${_fmtHundredthsBn(b)} = '
              '৳${_fmtHundredthsBn(sum)} = ${_bn(sum)} পয়সা।',
        ),
        presentation: {
          'mode': 'add_poisha',
          'aPoisha': a,
          'bPoisha': b,
          'totalPoisha': sum,
        },
      );
    }

    // Change: pay with whole taka notes, answer change in poisha.
    final price = rng.nextInt(25, level == 1 ? 400 : 1500);
    final noteTaka = ((price ~/ 100) + rng.nextInt(1, level == 1 ? 3 : 5));
    final paid = noteTaka * 100;
    final change = paid - price;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Ayesha buys school supplies for ৳${_fmtHundredths(price)}. '
            'She pays with ৳$noteTaka. How many poisha should she get back?',
        bn: 'আয়েশা স্কুলের জিনিস কেনে ৳${_fmtHundredthsBn(price)} টাকায়। '
            'সে ৳${_bn(noteTaka)} দেয়। ফেরত কত পয়সা পাবে?',
      ),
      correctAnswer: change.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Paid amount in poisha: $noteTaka × 100 = $paid.',
          bn: 'দেওয়া টাকা পয়সায়: ${_bn(noteTaka)} × ১০০ = ${_bn(paid)}।',
        ),
        LocalizedText(
          en: 'Subtract the price $price poisha from $paid.',
          bn: '${_bn(paid)} থেকে দাম ${_bn(price)} পয়সা বিয়োগ করো।',
        ),
        LocalizedText(
          en: 'Change = $change poisha.',
          bn: 'ফেরত = ${_bn(change)} পয়সা।',
        ),
      ],
      explanation: LocalizedText(
        en: '$paid − $price = $change poisha change.',
        bn: '${_bn(paid)} − ${_bn(price)} = ${_bn(change)} পয়সা ফেরত।',
      ),
      presentation: {
        'mode': 'change',
        'pricePoisha': price,
        'paidPoisha': paid,
        'changePoisha': change,
      },
    );
  }
}

/// Chapter 9 guardian: mix of DEC skills.
class Chapter9GuardianGenerator implements QuestionGenerator {
  const Chapter9GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    DecNotationGenerator(),
    DecTenthsHundredthsGenerator(),
    DecCompareGenerator(),
    DecAddSubGenerator(),
    DecMoneyGenerator(),
  ];

  @override
  String get id => 'DEC.GUARDIAN';
  @override
  String get skillId => 'DEC.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
