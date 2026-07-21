import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 14 — Triangles (Triangle Mountain, SRS 11.14).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// TRI.IDENTIFY: recognise a triangle among shapes / properties.
class TriIdentifyGenerator implements QuestionGenerator {
  const TriIdentifyGenerator();

  @override
  String get id => 'TRI.IDENTIFY';
  @override
  String get skillId => 'TRI.IDENTIFY';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 353 + level);
    final mode = rng.nextInt(0, 1);

    if (mode == 0) {
      final correct = 'triangle';
      final choices =
          rng.shuffled(['triangle', 'square', 'rectangle', 'circle']);
      final bnLabels = {
        'triangle': 'ত্রিভুজ',
        'square': 'বর্গ',
        'rectangle': 'আয়তক্ষেত্র',
        'circle': 'বৃত্ত',
      };
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: const LocalizedText(
          en: 'On Triangle Mountain, a closed shape has 3 straight sides '
              'and 3 corners. What is it?',
          bn: 'ত্রিভুজ পর্বতে একটি বদ্ধ আকৃতির ৩টি সরল বাহু ও ৩টি কোণা আছে। '
              'এটি কী?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'Count the sides: three straight sides mean a triangle.',
            bn: 'বাহু গোনো: তিনটি সরল বাহু মানে ত্রিভুজ।',
          ),
          const LocalizedText(
            en: 'A square has 4 sides; a circle has a curved edge.',
            bn: 'বর্গের ৪ বাহু; বৃত্তের বক্র কিনারা।',
          ),
          LocalizedText(
            en: 'The shape is a $correct.',
            bn: 'আকৃতিটি একটি ${bnLabels[correct]}।',
          ),
        ],
        explanation: LocalizedText(
          en: '3 sides and 3 vertices identify a $correct.',
          bn: '৩ বাহু ও ৩ শীর্ষবিন্দু মানে ${bnLabels[correct]}।',
        ),
        presentation: {
          'mode': 'name_shape',
          'answer': correct,
          'choiceValues': choices,
        },
        localizedChoices: [
          for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
        ],
      );
    }

    final correct = '3';
    final choices = rng.shuffled(['2', '3', '4', '5']);
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: const LocalizedText(
        en: 'How many sides does every triangle have?',
        bn: 'প্রতিটি ত্রিভুজের কয়টি বাহু আছে?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'The prefix “tri-” means three.',
          bn: '“ত্রি-” মানে তিন।',
        ),
        const LocalizedText(
          en: 'A triangle is a 3-sided polygon.',
          bn: 'ত্রিভুজ একটি ৩-বাহু বিশিষ্ট বহুভুজ।',
        ),
        LocalizedText(
          en: 'Every triangle has $correct sides.',
          bn: 'প্রতিটি ত্রিভুজের ${_bn(correct)}টি বাহু।',
        ),
      ],
      explanation: const LocalizedText(
        en: 'By definition a triangle has 3 sides.',
        bn: 'সংজ্ঞা অনুসারে ত্রিভুজের ৩টি বাহু।',
      ),
      presentation: {
        'mode': 'side_count',
        'answer': 3,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: _bn(c)),
      ],
    );
  }
}

/// TRI.SIDES_VERTICES: count sides / vertices / angles of a triangle.
class TriSidesVerticesGenerator implements QuestionGenerator {
  const TriSidesVerticesGenerator();

  @override
  String get id => 'TRI.SIDES_VERTICES';
  @override
  String get skillId => 'TRI.SIDES_VERTICES';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 359 + level);
    final ask = rng.pick(['sides', 'vertices', 'angles']);
    final answer = 3;
    final labelEn = ask;
    final labelBn = switch (ask) {
      'sides' => 'বাহু',
      'vertices' => 'শীর্ষবিন্দু',
      _ => 'কোণ',
    };

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A mountain climber draws one triangle. How many $labelEn '
            'does it have?',
        bn: 'একজন পর্বতারোহী একটি ত্রিভুজ আঁকে। এতে কয়টি $labelBn আছে?',
      ),
      correctAnswer: answer.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'A triangle is a closed 3-sided figure.',
          bn: 'ত্রিভুজ একটি বদ্ধ ৩-বাহু বিশিষ্ট চিত্র।',
        ),
        const LocalizedText(
          en: 'It also has 3 vertices and 3 angles — same count as sides.',
          bn: 'এর ৩টি শীর্ষবিন্দু ও ৩টি কোণও আছে — বাহুর সমান সংখ্যা।',
        ),
        LocalizedText(
          en: 'Number of $labelEn = $answer.',
          bn: '$labelBn-এর সংখ্যা = ${_bn(answer)}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Every triangle has 3 sides, 3 vertices and 3 angles. '
            'So $labelEn = $answer.',
        bn: 'প্রতিটি ত্রিভুজের ৩ বাহু, ৩ শীর্ষবিন্দু ও ৩ কোণ। '
            'তাই $labelBn = ${_bn(answer)}।',
      ),
      presentation: {
        'ask': ask,
        'answer': answer,
      },
    );
  }
}

/// TRI.CLASSIFY: classify by sides (equilateral / isosceles / scalene).
class TriClassifyGenerator implements QuestionGenerator {
  const TriClassifyGenerator();

  @override
  String get id => 'TRI.CLASSIFY';
  @override
  String get skillId => 'TRI.CLASSIFY';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 367 + level);
    final kind = rng.nextInt(0, 2); // 0 equilateral, 1 isosceles, 2 scalene
    late final List<int> sides;
    late final String typeEn;
    late final String typeBn;

    switch (kind) {
      case 0:
        final s = rng.nextInt(3, level == 1 ? 8 : 12);
        sides = [s, s, s];
        typeEn = 'equilateral';
        typeBn = 'সমবাহু';
      case 1:
        final a = rng.nextInt(3, level == 1 ? 8 : 12);
        var b = rng.nextInt(3, level == 1 ? 9 : 14);
        while (b == a) {
          b = rng.nextInt(3, level == 1 ? 9 : 14);
        }
        // Place the unequal side randomly.
        final pos = rng.nextInt(0, 2);
        sides = pos == 0 ? [b, a, a] : (pos == 1 ? [a, b, a] : [a, a, b]);
        typeEn = 'isosceles';
        typeBn = 'সমদ্বিবাহু';
      default:
        final a = rng.nextInt(3, 8);
        var b = rng.nextInt(3, 9);
        var c = rng.nextInt(3, 10);
        while (a == b ||
            b == c ||
            a == c ||
            a + b <= c ||
            a + c <= b ||
            b + c <= a) {
          b = rng.nextInt(3, 9);
          c = rng.nextInt(3, 10);
        }
        sides = [a, b, c];
        typeEn = 'scalene';
        typeBn = 'বিষমবাহু';
    }

    final choices = rng.shuffled(['equilateral', 'isosceles', 'scalene']);
    final bnLabels = {
      'equilateral': 'সমবাহু',
      'isosceles': 'সমদ্বিবাহু',
      'scalene': 'বিষমবাহু',
    };

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A triangle on the trail has sides ${sides[0]} cm, '
            '${sides[1]} cm and ${sides[2]} cm. Classify it by sides.',
        bn: 'পথে একটি ত্রিভুজের বাহু ${_bn(sides[0])} সেমি, '
            '${_bn(sides[1])} সেমি ও ${_bn(sides[2])} সেমি। '
            'বাহু অনুসারে শ্রেণিবিন্যাস করো।',
      ),
      correctAnswer: typeEn,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Equilateral: 3 equal sides. Isosceles: exactly 2 equal. '
              'Scalene: all different.',
          bn: 'সমবাহু: ৩ বাহু সমান। সমদ্বিবাহু: ঠিক ২ বাহু সমান। '
              'বিষমবাহু: সব বাহু আলাদা।',
        ),
        LocalizedText(
          en: 'Compare ${sides[0]}, ${sides[1]} and ${sides[2]}.',
          bn: '${_bn(sides[0])}, ${_bn(sides[1])} ও ${_bn(sides[2])} তুলনা করো।',
        ),
        LocalizedText(
          en: 'It is $typeEn.',
          bn: 'এটি $typeBn।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Sides ${sides.join(', ')} → $typeEn triangle.',
        bn: 'বাহু ${sides.map(_bn).join(', ')} → $typeBn ত্রিভুজ।',
      ),
      presentation: {
        'sides': sides,
        'type': typeEn,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
      ],
    );
  }
}

/// TRI.CONSTRUCT: triangle inequality / missing equal side.
class TriConstructGenerator implements QuestionGenerator {
  const TriConstructGenerator();

  @override
  String get id => 'TRI.CONSTRUCT';
  @override
  String get skillId => 'TRI.CONSTRUCT';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 373 + level);
    final mode = level == 1 || rng.nextBool();

    if (mode) {
      // Complete an isosceles / equilateral triangle.
      final equal = rng.nextInt(4, level == 1 ? 9 : 14);
      final base = rng.nextInt(3, equal); // keep inequality easy
      // Ensure equal+equal > base (always) and equal+base > equal.
      final correct = equal.toString();
      final distractors = <int>{
        base,
        equal + 1,
        equal - 1 < 1 ? equal + 2 : equal - 1,
        base + equal,
      }..remove(equal);
      while (distractors.length < 3) {
        distractors.add(equal + distractors.length + 1);
      }
      final choiceNums = rng.shuffled([equal, ...distractors.take(3)]);
      final choices = choiceNums.map((n) => n.toString()).toList();
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Build an isosceles triangle with base $base cm and two equal '
              'sides. One equal side is $equal cm. What must the other equal '
              'side be (cm)?',
          bn: '$base সেমি ভূমি ও দুটি সমান বাহু দিয়ে সমদ্বিবাহু ত্রিভুজ গঠন করো। '
              'একটি সমান বাহু ${_bn(equal)} সেমি। অন্য সমান বাহু কত সেমি হবে?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'In an isosceles triangle the two equal sides match.',
            bn: 'সমদ্বিবাহু ত্রিভুজে দুটি সমান বাহু মিলে যায়।',
          ),
          LocalizedText(
            en: 'Copy the known equal side: $equal cm.',
            bn: 'জানা সমান বাহুটিই নকল করো: ${_bn(equal)} সেমি।',
          ),
          LocalizedText(
            en: 'The other equal side is $equal cm.',
            bn: 'অন্য সমান বাহু ${_bn(equal)} সেমি।',
          ),
        ],
        explanation: LocalizedText(
          en: 'Isosceles equal sides match, so the side is $equal cm.',
          bn: 'সমদ্বিবাহুতে সমান বাহু মিলে, তাই বাহু ${_bn(equal)} সেমি।',
        ),
        presentation: {
          'mode': 'isosceles_side',
          'base': base,
          'equal': equal,
          'choiceValues': choices,
        },
        localizedChoices: [
          for (final n in choiceNums)
            LocalizedText(en: n.toString(), bn: _bn(n)),
        ],
      );
    }

    // Which set can form a triangle?
    final a = rng.nextInt(3, 8);
    final b = rng.nextInt(3, 8);
    final c = a + b - 1; // always valid: a+b > c, and others ok if c >= each
    final valid = [a, b, c]..sort();
    String fmt(List<int> s) => '${s[0]}, ${s[1]}, ${s[2]}';
    final correct = fmt(valid);
    final optionSet = <String>{correct};
    // Invalid: third side too long.
    optionSet.add(fmt([a, b, a + b + 1]..sort()));
    // Invalid: two equal sides with oversized third.
    optionSet.add(fmt([a, a, a + b + 3]..sort()));
    // Fixed invalid decoy, with fallbacks if it collides.
    for (final decoy in [
      [2, 3, 9],
      [1, 1, 8],
      [4, 5, 12],
      [3, 4, 10],
    ]) {
      optionSet.add(fmt(List<int>.from(decoy)..sort()));
      if (optionSet.length >= 4) break;
    }
    var pad = 1;
    while (optionSet.length < 4) {
      optionSet.add(fmt([2, 2, 10 + pad]));
      pad++;
    }
    final options = rng.shuffled(optionSet.take(4).toList());

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Which set of side lengths (cm) can form a triangle?',
        bn: 'কোন বাহুর দৈর্ঘ্যের সেট (সেমি) দিয়ে ত্রিভুজ গঠন করা যায়?',
      ),
      correctAnswer: correct,
      choices: options,
      hints: [
        const LocalizedText(
          en: 'Any two sides added must be greater than the third side.',
          bn: 'যেকোনো দুই বাহুর যোগফল তৃতীয় বাহুর চেয়ে বড় হতে হবে।',
        ),
        const LocalizedText(
          en: 'Check each option with that rule.',
          bn: 'প্রতিটি বিকল্প সেই নিয়মে যাচাই করো।',
        ),
        LocalizedText(
          en: 'Only $correct works.',
          bn: 'শুধু ${_bn(correct)} কাজ করে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'For $correct: each pair sum beats the third side.',
        bn: '$correct-এর জন্য প্রতি জোড়ার যোগফল তৃতীয় বাহুকে ছাড়ায়।',
      ),
      presentation: {
        'mode': 'triangle_inequality',
        'sides': valid,
        'choiceValues': options,
      },
      localizedChoices: [
        for (final o in options)
          LocalizedText(en: o, bn: BanglaDigits.toBangla(o)),
      ],
    );
  }
}

/// Chapter 14 guardian: mix of TRI skills.
class Chapter14GuardianGenerator implements QuestionGenerator {
  const Chapter14GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    TriIdentifyGenerator(),
    TriSidesVerticesGenerator(),
    TriClassifyGenerator(),
    TriConstructGenerator(),
  ];

  @override
  String get id => 'TRI.GUARDIAN';
  @override
  String get skillId => 'TRI.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
