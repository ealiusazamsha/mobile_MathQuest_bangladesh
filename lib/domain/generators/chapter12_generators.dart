import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 12 — Data (Data Garden, SRS 11.12).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

String _tallyMarks(int n) {
  final fives = n ~/ 5;
  final rem = n % 5;
  final parts = <String>[];
  for (var i = 0; i < fives; i++) {
    parts.add('|||||');
  }
  if (rem > 0) parts.add('|' * rem);
  return parts.join(' ');
}

/// DATA.COLLECT: count items in a simple collected list.
class DataCollectGenerator implements QuestionGenerator {
  const DataCollectGenerator();

  @override
  String get id => 'DATA.COLLECT';
  @override
  String get skillId => 'DATA.COLLECT';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 307 + level);
    final items = <({String en, String bn})>[
      (en: 'mango', bn: 'আম'),
      (en: 'lychee', bn: 'লিচু'),
      (en: 'rose', bn: 'গোলাপ'),
      (en: 'banana', bn: 'কলা'),
    ];
    final target = items[rng.nextInt(0, items.length - 1)];
    final length = level == 1 ? 6 : (level == 2 ? 8 : 10);
    final list = <({String en, String bn})>[];
    var count = 0;
    for (var i = 0; i < length; i++) {
      final item = items[rng.nextInt(0, items.length - 1)];
      list.add(item);
      if (item.en == target.en) count++;
    }
    // Guarantee at least one of the target.
    if (count == 0) {
      list[0] = target;
      count = 1;
    }
    final listEn = list.map((e) => e.en).join(', ');
    final listBn = list.map((e) => e.bn).join(', ');

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'In Data Garden the children collected: $listEn. '
            'How many ${target.en}s are there?',
        bn: 'উপাত্ত বাগানে শিশুরা সংগ্রহ করেছে: $listBn। '
            'মোট কতটি ${target.bn} আছে?',
      ),
      correctAnswer: count.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Look only for the word "${target.en}".',
          bn: 'শুধু "${target.bn}" শব্দটি খুঁজে দেখো।',
        ),
        const LocalizedText(
          en: 'Count carefully from left to right.',
          bn: 'বাম থেকে ডানে সাবধানে গোনো।',
        ),
        LocalizedText(
          en: 'There are $count ${target.en}(s).',
          bn: '${_bn(count)}টি ${target.bn} আছে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Counting "${target.en}" in the list gives $count.',
        bn: 'তালিকায় "${target.bn}" গুনলে ${_bn(count)} পাওয়া যায়।',
      ),
      presentation: {
        'target': target.en,
        'count': count,
        'items': list.map((e) => e.en).toList(),
      },
    );
  }
}

/// DATA.TALLY: read or write tally marks.
class DataTallyGenerator implements QuestionGenerator {
  const DataTallyGenerator();

  @override
  String get id => 'DATA.TALLY';
  @override
  String get skillId => 'DATA.TALLY';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 311 + level);
    final n = rng.nextInt(
        level == 1 ? 3 : 5, level == 1 ? 8 : (level == 2 ? 12 : 16));
    final marks = _tallyMarks(n);
    final correct = n.toString();
    final distractors = <int>{n + 1, n - 1, n + 5, n + 2}..remove(n);
    distractors.removeWhere((d) => d < 1);
    while (distractors.length < 3) {
      distractors.add(n + distractors.length + 2);
    }
    final choiceNums = rng.shuffled([n, ...distractors.take(3)]);
    final choices = choiceNums.map((v) => v.toString()).toList();

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Garden keepers made this tally: $marks\n'
            'How many votes does it show?',
        bn: 'বাগানরক্ষীরা এই ট্যালি করেছে: $marks\n'
            'এতে কতটি ভোট দেখানো হয়েছে?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Each ||||| group (five sticks) stands for 5.',
          bn: 'প্রতিটি ||||| দল (পাঁচটি দাগ) মানে ৫।',
        ),
        const LocalizedText(
          en: 'Count groups of 5, then add the leftover sticks.',
          bn: '৫-এর দল গোনো, তারপর বাকি দাগ যোগ করো।',
        ),
        LocalizedText(
          en: 'The tally shows $n.',
          bn: 'ট্যালিতে ${_bn(n)} দেখায়।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The tally $marks equals $n.',
        bn: 'ট্যালি $marks মানে ${_bn(n)}।',
      ),
      presentation: {
        'tally': marks,
        'value': n,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final v in choiceNums) LocalizedText(en: v.toString(), bn: _bn(v)),
      ],
    );
  }
}

/// DATA.TABLES: read a small frequency table.
class DataTablesGenerator implements QuestionGenerator {
  const DataTablesGenerator();

  @override
  String get id => 'DATA.TABLES';
  @override
  String get skillId => 'DATA.TABLES';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 313 + level);
    final labels = <({String en, String bn})>[
      (en: 'Rose', bn: 'গোলাপ'),
      (en: 'Marigold', bn: 'গাঁদা'),
      (en: 'Jasmine', bn: 'জুঁই'),
      (en: 'Tulsi', bn: 'তুলসী'),
    ];
    final used = labels.take(level == 1 ? 3 : 4).toList();
    final counts = <int>[];
    for (var i = 0; i < used.length; i++) {
      counts.add(rng.nextInt(2, level == 1 ? 8 : 12));
    }
    // Ensure unique max for interpret-style ask.
    if (counts.toSet().length < used.length) {
      counts[0] = counts.reduce((a, b) => a > b ? a : b) + 2;
    }
    final askIndex = rng.nextInt(0, used.length - 1);
    final answer = counts[askIndex];
    final tableEn = [
      for (var i = 0; i < used.length; i++) '${used[i].en}: ${counts[i]}',
    ].join(' | ');
    final tableBn = [
      for (var i = 0; i < used.length; i++) '${used[i].bn}: ${_bn(counts[i])}',
    ].join(' | ');

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Flower table in Data Garden — $tableEn\n'
            'How many ${used[askIndex].en} plants were counted?',
        bn: 'উপাত্ত বাগানের ফুলের সারণি — $tableBn\n'
            '${used[askIndex].bn} গাছ কতটি গোনা হয়েছে?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        LocalizedText(
          en: 'Find the row (or cell) labelled ${used[askIndex].en}.',
          bn: '${used[askIndex].bn} লেবেলযুক্ত ঘরটি খুঁজে নাও।',
        ),
        const LocalizedText(
          en: 'Read the number next to that label. Do not add other rows.',
          bn: 'সেই লেবেলের পাশের সংখ্যা পড়ো। অন্য সারি যোগ কোরো না।',
        ),
        LocalizedText(
          en: 'The table shows $answer ${used[askIndex].en} plants.',
          bn: 'সারণিতে ${_bn(answer)}টি ${used[askIndex].bn} আছে।',
        ),
      ],
      explanation: LocalizedText(
        en: '${used[askIndex].en} → $answer.',
        bn: '${used[askIndex].bn} → ${_bn(answer)}।',
      ),
      presentation: {
        'labels': used.map((e) => e.en).toList(),
        'counts': counts,
        'askIndex': askIndex,
        'answer': answer,
      },
    );
  }
}

/// DATA.INTERPRET: which category is most / least / total.
class DataInterpretGenerator implements QuestionGenerator {
  const DataInterpretGenerator();

  @override
  String get id => 'DATA.INTERPRET';
  @override
  String get skillId => 'DATA.INTERPRET';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 317 + level);
    final cats = <({String en, String bn})>[
      (en: 'boats', bn: 'নৌকা'),
      (en: 'rickshaws', bn: 'রিকশা'),
      (en: 'buses', bn: 'বাস'),
      (en: 'vans', bn: 'ভ্যান'),
    ];
    final used = cats.take(3).toList();
    final counts = <int>[
      rng.nextInt(3, 9),
      rng.nextInt(3, 9),
      rng.nextInt(3, 9),
    ];
    // Force a unique maximum and unique minimum.
    counts[0] = 12;
    counts[1] = 4;
    counts[2] = 7;
    // Light shuffle of assignment.
    final order = rng.shuffled([0, 1, 2]);
    final orderedCounts = [
      counts[order[0]],
      counts[order[1]],
      counts[order[2]]
    ];
    final maxIdx = orderedCounts.indexOf(12);
    final minIdx = orderedCounts.indexOf(4);
    final mode = rng.nextInt(0, level == 1 ? 1 : 2); // 0 most, 1 least, 2 total

    final tableEn = [
      for (var i = 0; i < used.length; i++)
        '${used[i].en}: ${orderedCounts[i]}',
    ].join(', ');
    final tableBn = [
      for (var i = 0; i < used.length; i++)
        '${used[i].bn}: ${_bn(orderedCounts[i])}',
    ].join(', ');

    if (mode == 2) {
      final total = orderedCounts.fold<int>(0, (a, b) => a + b);
      final correct = total.toString();
      final distractors = <int>{
        total - orderedCounts[0],
        total + 1,
        orderedCounts.reduce((a, b) => a > b ? a : b),
      }..remove(total);
      while (distractors.length < 3) {
        distractors.add(total + distractors.length + 2);
      }
      final choiceNums = rng.shuffled([total, ...distractors.take(3)]);
      final choices = choiceNums.map((n) => n.toString()).toList();
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Vehicles counted near the river: $tableEn. '
              'What is the total number of vehicles?',
          bn: 'নদীর কাছে গাড়ি গোনা হয়েছে: $tableBn। '
              'মোট কতটি যানবাহন?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'Add every category in the table.',
            bn: 'সারণির প্রতিটি শ্রেণি যোগ করো।',
          ),
          LocalizedText(
            en: 'Number sentence: ${orderedCounts.join(' + ')} = ?',
            bn: 'গাণিতিক বাক্য: ${orderedCounts.map(_bn).join(' + ')} = ?',
          ),
          LocalizedText(
            en: 'Total = $total.',
            bn: 'মোট = ${_bn(total)}।',
          ),
        ],
        explanation: LocalizedText(
          en: '${orderedCounts.join(' + ')} = $total.',
          bn: '${orderedCounts.map(_bn).join(' + ')} = ${_bn(total)}।',
        ),
        presentation: {
          'mode': 'total',
          'labels': used.map((e) => e.en).toList(),
          'counts': orderedCounts,
          'answer': total,
          'choiceValues': choices,
        },
      );
    }

    final askMost = mode == 0;
    final idx = askMost ? maxIdx : minIdx;
    final correct = used[idx].en;
    final choices = rng.shuffled(used.map((e) => e.en).toList());
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'Vehicles counted near the river: $tableEn. '
            'Which type was counted ${askMost ? 'the most' : 'the least'}?',
        bn: 'নদীর কাছে গাড়ি গোনা হয়েছে: $tableBn। '
            'কোন ধরন ${askMost ? 'সবচেয়ে বেশি' : 'সবচেয়ে কম'} গোনা হয়েছে?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        LocalizedText(
          en: askMost
              ? 'Compare the numbers and find the largest.'
              : 'Compare the numbers and find the smallest.',
          bn: askMost
              ? 'সংখ্যাগুলো তুলনা করে সবচেয়ে বড়টি খুঁজে নাও।'
              : 'সংখ্যাগুলো তুলনা করে সবচেয়ে ছোটটি খুঁজে নাও।',
        ),
        LocalizedText(
          en: 'The ${askMost ? 'largest' : 'smallest'} count is '
              '${orderedCounts[idx]}.',
          bn: '${askMost ? 'সবচেয়ে বড়' : 'সবচেয়ে ছোট'} সংখ্যা '
              '${_bn(orderedCounts[idx])}।',
        ),
        LocalizedText(
          en: 'That belongs to $correct.',
          bn: 'এটি ${used[idx].bn}-এর।',
        ),
      ],
      explanation: LocalizedText(
        en: '$correct has ${orderedCounts[idx]}, which is '
            '${askMost ? 'greatest' : 'least'}.',
        bn: '${used[idx].bn}-এর ${_bn(orderedCounts[idx])}, যা '
            '${askMost ? 'সবচেয়ে বেশি' : 'সবচেয়ে কম'}।',
      ),
      presentation: {
        'mode': askMost ? 'most' : 'least',
        'labels': used.map((e) => e.en).toList(),
        'counts': orderedCounts,
        'answer': correct,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices)
          LocalizedText(
            en: c,
            bn: used.firstWhere((e) => e.en == c).bn,
          ),
      ],
    );
  }
}

/// Chapter 12 guardian: mix of DATA skills.
class Chapter12GuardianGenerator implements QuestionGenerator {
  const Chapter12GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    DataCollectGenerator(),
    DataTallyGenerator(),
    DataTablesGenerator(),
    DataInterpretGenerator(),
  ];

  @override
  String get id => 'DATA.GUARDIAN';
  @override
  String get skillId => 'DATA.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
