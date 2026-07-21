import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 10 — Measurement (Measurement Workshop, SRS 11.10).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// MEA.LENGTH: length problems with cm and m.
class MeaLengthGenerator implements QuestionGenerator {
  const MeaLengthGenerator();

  @override
  String get id => 'MEA.LENGTH';
  @override
  String get skillId => 'MEA.LENGTH';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 241 + level);
    final convert = rng.nextBool();

    if (convert) {
      final metres = rng.nextInt(1, level == 1 ? 5 : (level == 2 ? 12 : 25));
      final answer = metres * 100;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'A boat rope is $metres m long. How many centimetres is that?',
          bn: 'একটি নৌকার দড়ি ${_bn(metres)} মিটার লম্বা। '
              'এটি কত সেন্টিমিটার?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: '1 metre = 100 centimetres.',
            bn: '১ মিটার = ১০০ সেন্টিমিটার।',
          ),
          LocalizedText(
            en: 'Multiply: $metres × 100.',
            bn: 'গুণ করো: ${_bn(metres)} × ১০০।',
          ),
          LocalizedText(
            en: 'The rope is $answer cm.',
            bn: 'দড়িটি ${_bn(answer)} সেমি।',
          ),
        ],
        explanation: LocalizedText(
          en: '$metres m = $metres × 100 = $answer cm.',
          bn: '${_bn(metres)} মি = ${_bn(metres)} × ১০০ = ${_bn(answer)} সেমি।',
        ),
        presentation: {
          'mode': 'm_to_cm',
          'metres': metres,
          'centimetres': answer,
        },
      );
    }

    final a = rng.nextInt(20, level == 1 ? 80 : 150);
    final b = rng.nextInt(10, level == 1 ? 60 : 120);
    final add = rng.nextBool();
    var longer = a > b ? a : b;
    final shorter = a > b ? b : a;
    if (!add && longer == shorter) longer += rng.nextInt(5, 20);
    final answer = add ? a + b : longer - shorter;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: add
          ? LocalizedText(
              en: 'Rahim’s stick is $a cm. He joins another stick of $b cm. '
                  'What is the total length in cm?',
              bn: 'রাহিমের লাঠি ${_bn(a)} সেমি। সে আরও ${_bn(b)} সেমির '
                  'একটি লাঠি জোড়া দেয়। মোট দৈর্ঘ্য কত সেমি?',
            )
          : LocalizedText(
              en: 'A classroom bench is $longer cm. A desk is $shorter cm. '
                  'How much longer is the bench (cm)?',
              bn: 'ক্লাসের বেঞ্চ ${_bn(longer)} সেমি। ডেস্ক ${_bn(shorter)} সেমি। '
                  'বেঞ্চ কত সেমি লম্বা?',
            ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: add
              ? 'Add the two lengths in centimetres.'
              : 'Subtract the shorter length from the longer one.',
          bn: add
              ? 'দুটি দৈর্ঘ্য সেন্টিমিটারে যোগ করো।'
              : 'বড় দৈর্ঘ্য থেকে ছোটটি বিয়োগ করো।',
        ),
        LocalizedText(
          en: add
              ? 'Number sentence: $a + $b = ?'
              : 'Number sentence: $longer − $shorter = ?',
          bn: add
              ? 'গাণিতিক বাক্য: ${_bn(a)} + ${_bn(b)} = ?'
              : 'গাণিতিক বাক্য: ${_bn(longer)} − ${_bn(shorter)} = ?',
        ),
        LocalizedText(
          en: 'The answer is $answer cm.',
          bn: 'উত্তর ${_bn(answer)} সেমি।',
        ),
      ],
      explanation: LocalizedText(
        en: add
            ? '$a cm + $b cm = $answer cm.'
            : '$longer cm − $shorter cm = $answer cm.',
        bn: add
            ? '${_bn(a)} সেমি + ${_bn(b)} সেমি = ${_bn(answer)} সেমি।'
            : '${_bn(longer)} সেমি − ${_bn(shorter)} সেমি = ${_bn(answer)} সেমি।',
      ),
      presentation: {
        'mode': add ? 'add_cm' : 'diff_cm',
        'a': add ? a : longer,
        'b': add ? b : shorter,
        'answerCm': answer,
      },
    );
  }
}

/// MEA.MASS: mass problems with g and kg.
class MeaMassGenerator implements QuestionGenerator {
  const MeaMassGenerator();

  @override
  String get id => 'MEA.MASS';
  @override
  String get skillId => 'MEA.MASS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 251 + level);
    final convert = level == 1 || rng.nextBool();

    if (convert) {
      final kg = rng.nextInt(1, level == 1 ? 5 : (level == 2 ? 10 : 20));
      final answer = kg * 1000;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'A sack of rice at the market weighs $kg kg. '
              'How many grams is that?',
          bn: 'বাজারে এক বস্তা চালের ওজন ${_bn(kg)} কেজি। '
              'এটি কত গ্রাম?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: '1 kilogram = 1000 grams.',
            bn: '১ কিলোগ্রাম = ১০০০ গ্রাম।',
          ),
          LocalizedText(
            en: 'Multiply: $kg × 1000.',
            bn: 'গুণ করো: ${_bn(kg)} × ১০০০।',
          ),
          LocalizedText(
            en: 'The sack is $answer g.',
            bn: 'বস্তাটি ${_bn(answer)} গ্রাম।',
          ),
        ],
        explanation: LocalizedText(
          en: '$kg kg = $kg × 1000 = $answer g.',
          bn: '${_bn(kg)} কেজি = ${_bn(kg)} × ১০০০ = ${_bn(answer)} গ্রাম।',
        ),
        presentation: {'mode': 'kg_to_g', 'kg': kg, 'grams': answer},
      );
    }

    final a = rng.nextInt(100, level == 2 ? 800 : 1500);
    final b = rng.nextInt(50, level == 2 ? 600 : 1200);
    final total = a + b;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Fatema buys $a g of lentils and $b g of sugar. '
            'What is the total mass in grams?',
        bn: 'ফাতেমা ${_bn(a)} গ্রাম ডাল ও ${_bn(b)} গ্রাম চিনি কেনে। '
            'মোট ওজন কত গ্রাম?',
      ),
      correctAnswer: total.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Add both masses in grams.',
          bn: 'দুটি ওজন গ্রামে যোগ করো।',
        ),
        LocalizedText(
          en: 'Number sentence: $a + $b = ?',
          bn: 'গাণিতিক বাক্য: ${_bn(a)} + ${_bn(b)} = ?',
        ),
        LocalizedText(
          en: 'Total mass = $total g.',
          bn: 'মোট ওজন = ${_bn(total)} গ্রাম।',
        ),
      ],
      explanation: LocalizedText(
        en: '$a g + $b g = $total g.',
        bn: '${_bn(a)} গ্রাম + ${_bn(b)} গ্রাম = ${_bn(total)} গ্রাম।',
      ),
      presentation: {
        'mode': 'add_g',
        'a': a,
        'b': b,
        'grams': total,
      },
    );
  }
}

/// MEA.CAPACITY: capacity problems with ml and l.
class MeaCapacityGenerator implements QuestionGenerator {
  const MeaCapacityGenerator();

  @override
  String get id => 'MEA.CAPACITY';
  @override
  String get skillId => 'MEA.CAPACITY';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 257 + level);
    final convert = rng.nextBool();

    if (convert) {
      final litres = rng.nextInt(1, level == 1 ? 4 : (level == 2 ? 8 : 15));
      final answer = litres * 1000;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'A water jar holds $litres l. How many millilitres is that?',
          bn: 'একটি পানির কলসি ${_bn(litres)} লিটার ধরে। '
              'এটি কত মিলিলিটার?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: '1 litre = 1000 millilitres.',
            bn: '১ লিটার = ১০০০ মিলিলিটার।',
          ),
          LocalizedText(
            en: 'Multiply: $litres × 1000.',
            bn: 'গুণ করো: ${_bn(litres)} × ১০০০।',
          ),
          LocalizedText(
            en: 'The jar holds $answer ml.',
            bn: 'কলসিটি ${_bn(answer)} মিলি ধরে।',
          ),
        ],
        explanation: LocalizedText(
          en: '$litres l = $litres × 1000 = $answer ml.',
          bn: '${_bn(litres)} লি = ${_bn(litres)} × ১০০০ = ${_bn(answer)} মিলি।',
        ),
        presentation: {
          'mode': 'l_to_ml',
          'litres': litres,
          'millilitres': answer,
        },
      );
    }

    final cup = rng.nextInt(100, level == 1 ? 300 : 500);
    final cups = rng.nextInt(2, level == 1 ? 5 : 8);
    final answer = cup * cups;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Karim pours $cups cups of juice. Each cup is $cup ml. '
            'How many millilitres did he pour in total?',
        bn: 'করিম ${_bn(cups)} কাপ রস ঢালে। প্রতি কাপে ${_bn(cup)} মিলি। '
            'সে মোট কত মিলিলিটার ঢালল?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Equal cups mean multiplication.',
          bn: 'সমান কাপ মানে গুণ।',
        ),
        LocalizedText(
          en: 'Number sentence: $cups × $cup = ?',
          bn: 'গাণিতিক বাক্য: ${_bn(cups)} × ${_bn(cup)} = ?',
        ),
        LocalizedText(
          en: 'Total = $answer ml.',
          bn: 'মোট = ${_bn(answer)} মিলি।',
        ),
      ],
      explanation: LocalizedText(
        en: '$cups × $cup ml = $answer ml.',
        bn: '${_bn(cups)} × ${_bn(cup)} মিলি = ${_bn(answer)} মিলি।',
      ),
      presentation: {
        'mode': 'cups_ml',
        'cupMl': cup,
        'cups': cups,
        'millilitres': answer,
      },
    );
  }
}

/// MEA.CONVERSION: choose the correct simple unit conversion.
class MeaConversionGenerator implements QuestionGenerator {
  const MeaConversionGenerator();

  @override
  String get id => 'MEA.CONVERSION';
  @override
  String get skillId => 'MEA.CONVERSION';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 263 + level);
    final kind = rng.nextInt(0, 2); // 0 length, 1 mass, 2 capacity

    late final int from;
    late final int correctNum;
    late final String fromUnitEn;
    late final String fromUnitBn;
    late final String toUnitEn;
    late final String toUnitBn;
    late final int factor;

    switch (kind) {
      case 0:
        from = rng.nextInt(1, level == 1 ? 6 : 15);
        factor = 100;
        correctNum = from * factor;
        fromUnitEn = 'm';
        fromUnitBn = 'মি';
        toUnitEn = 'cm';
        toUnitBn = 'সেমি';
      case 1:
        from = rng.nextInt(1, level == 1 ? 5 : 12);
        factor = 1000;
        correctNum = from * factor;
        fromUnitEn = 'kg';
        fromUnitBn = 'কেজি';
        toUnitEn = 'g';
        toUnitBn = 'গ্রাম';
      default:
        from = rng.nextInt(1, level == 1 ? 5 : 10);
        factor = 1000;
        correctNum = from * factor;
        fromUnitEn = 'l';
        fromUnitBn = 'লি';
        toUnitEn = 'ml';
        toUnitBn = 'মিলি';
    }

    String label(int n) => '$n $toUnitEn';
    String labelBn(int n) => '${_bn(n)} $toUnitBn';
    final correct = label(correctNum);
    final distractorNums = <int>{
      from * (factor == 100 ? 10 : 100),
      from + factor,
      from,
      correctNum + factor,
    }..remove(correctNum);
    while (distractorNums.length < 3) {
      distractorNums.add(correctNum + distractorNums.length * 10 + 10);
    }
    final choiceNums = rng.shuffled([correctNum, ...distractorNums.take(3)]);
    final choices = choiceNums.map(label).toList();

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'In the workshop, convert: $from $fromUnitEn = ?',
        bn: 'কর্মশালায় একক বদলাও: ${_bn(from)} $fromUnitBn = ?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        LocalizedText(
          en: 'Remember: 1 $fromUnitEn = $factor $toUnitEn.',
          bn: 'মনে রাখো: ১ $fromUnitBn = ${_bn(factor)} $toUnitBn।',
        ),
        LocalizedText(
          en: 'Multiply $from by $factor.',
          bn: '${_bn(from)}-কে ${_bn(factor)} দিয়ে গুণ করো।',
        ),
        LocalizedText(
          en: 'The correct conversion is $correct.',
          bn: 'সঠিক রূপান্তর ${labelBn(correctNum)}।',
        ),
      ],
      explanation: LocalizedText(
        en: '$from $fromUnitEn = $from × $factor = $correct.',
        bn: '${_bn(from)} $fromUnitBn = ${_bn(from)} × ${_bn(factor)} = '
            '${labelBn(correctNum)}।',
      ),
      presentation: {
        'from': from,
        'factor': factor,
        'correctNum': correctNum,
        'kind': kind == 0 ? 'length' : (kind == 1 ? 'mass' : 'capacity'),
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final n in choiceNums) LocalizedText(en: label(n), bn: labelBn(n)),
      ],
    );
  }
}

/// MEA.WORD_PROBLEMS: mixed measurement stories.
class MeaWordProblemsGenerator implements QuestionGenerator {
  const MeaWordProblemsGenerator();

  @override
  String get id => 'MEA.WORD_PROBLEMS';
  @override
  String get skillId => 'MEA.WORD_PROBLEMS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 269 + level);
    final story = rng.nextInt(0, 2);

    if (story == 0) {
      // Ribbon / fabric length.
      final pieces = rng.nextInt(2, level == 1 ? 4 : 6);
      final eachCm = rng.nextInt(10, level == 1 ? 40 : 80);
      final answer = pieces * eachCm;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Ayesha cuts $pieces equal ribbons for school craft. '
              'Each ribbon is $eachCm cm. How many centimetres of ribbon '
              'does she use?',
          bn: 'আয়েশা স্কুলের হস্তশিল্পের জন্য ${_bn(pieces)}টি সমান ফিতা কাটে। '
              'প্রতিটি ফিতা ${_bn(eachCm)} সেমি। সে মোট কত সেন্টিমিটার ফিতা ব্যবহার করে?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: 'Equal pieces point to multiplication.',
            bn: 'সমান টুকরো মানে গুণ।',
          ),
          LocalizedText(
            en: 'Number sentence: $pieces × $eachCm = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(pieces)} × ${_bn(eachCm)} = ?',
          ),
          LocalizedText(
            en: 'She uses $answer cm.',
            bn: 'সে ${_bn(answer)} সেমি ব্যবহার করে।',
          ),
        ],
        explanation: LocalizedText(
          en: '$pieces × $eachCm cm = $answer cm.',
          bn: '${_bn(pieces)} × ${_bn(eachCm)} সেমি = ${_bn(answer)} সেমি।',
        ),
        presentation: {
          'mode': 'ribbon',
          'pieces': pieces,
          'eachCm': eachCm,
          'answer': answer,
        },
      );
    }

    if (story == 1) {
      // Market bag mass.
      final bagKg = rng.nextInt(1, level == 1 ? 3 : 6);
      final extraG = rng.nextInt(1, level == 1 ? 5 : 9) * 100;
      final answer = bagKg * 1000 + extraG;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Rahim’s market bag holds $bagKg kg of potatoes and '
              'another $extraG g of onions. What is the total mass in grams?',
          bn: 'রাহিমের বাজারের থলেতে ${_bn(bagKg)} কেজি আলু এবং '
              'আরও ${_bn(extraG)} গ্রাম পেঁয়াজ আছে। মোট ওজন কত গ্রাম?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: 'Change kilograms to grams first.',
            bn: 'আগে কিলোগ্রামকে গ্রামে বদলাও।',
          ),
          LocalizedText(
            en: '$bagKg kg = ${bagKg * 1000} g, then add $extraG g.',
            bn: '${_bn(bagKg)} কেজি = ${_bn(bagKg * 1000)} গ্রাম, '
                'তারপর ${_bn(extraG)} গ্রাম যোগ করো।',
          ),
          LocalizedText(
            en: 'Total = $answer g.',
            bn: 'মোট = ${_bn(answer)} গ্রাম।',
          ),
        ],
        explanation: LocalizedText(
          en: '$bagKg × 1000 + $extraG = $answer g.',
          bn: '${_bn(bagKg)} × ১০০০ + ${_bn(extraG)} = ${_bn(answer)} গ্রাম।',
        ),
        presentation: {
          'mode': 'bag_mass',
          'kg': bagKg,
          'extraG': extraG,
          'answer': answer,
        },
      );
    }

    // Shared water from a bottle.
    final bottleMl = rng.nextInt(2, level == 1 ? 5 : 8) * 500;
    final friends = rng.nextInt(2, level == 1 ? 4 : 5);
    // Exact share.
    final answer = bottleMl ~/ friends;
    final exactBottle = answer * friends;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'On a boat trip, $friends friends share $exactBottle ml of water '
            'equally. How many millilitres does each friend get?',
        bn: 'নৌকা ভ্রমণে ${_bn(friends)} বন্ধু ${_bn(exactBottle)} মিলি পানি '
            'সমান ভাগ করে। প্রত্যেকে কত মিলিলিটার পায়?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Equal sharing means division.',
          bn: 'সমান ভাগ মানে ভাগ।',
        ),
        LocalizedText(
          en: 'Number sentence: $exactBottle ÷ $friends = ?',
          bn: 'গাণিতিক বাক্য: ${_bn(exactBottle)} ÷ ${_bn(friends)} = ?',
        ),
        LocalizedText(
          en: 'Each friend gets $answer ml.',
          bn: 'প্রত্যেকে ${_bn(answer)} মিলি পায়।',
        ),
      ],
      explanation: LocalizedText(
        en: '$exactBottle ÷ $friends = $answer ml each.',
        bn: '${_bn(exactBottle)} ÷ ${_bn(friends)} = প্রত্যেকে ${_bn(answer)} মিলি।',
      ),
      presentation: {
        'mode': 'share_ml',
        'totalMl': exactBottle,
        'friends': friends,
        'answer': answer,
      },
    );
  }
}

/// Chapter 10 guardian: mix of MEA skills.
class Chapter10GuardianGenerator implements QuestionGenerator {
  const Chapter10GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    MeaLengthGenerator(),
    MeaMassGenerator(),
    MeaCapacityGenerator(),
    MeaConversionGenerator(),
    MeaWordProblemsGenerator(),
  ];

  @override
  String get id => 'MEA.GUARDIAN';
  @override
  String get skillId => 'MEA.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
