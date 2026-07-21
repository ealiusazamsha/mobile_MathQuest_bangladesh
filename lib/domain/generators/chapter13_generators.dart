import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 13 — Lines and Angles (Angle Laboratory, SRS 11.13).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

/// GEO.LINES: identify straight line / curved line / parallel / intersecting.
class GeoLinesGenerator implements QuestionGenerator {
  const GeoLinesGenerator();

  @override
  String get id => 'GEO.LINES';
  @override
  String get skillId => 'GEO.LINES';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 331 + level);
    final items = <({LocalizedText prompt, String answer, String enHint})>[
      (
        prompt: const LocalizedText(
          en: 'In the Angle Laboratory, two rails never meet and stay the '
              'same distance apart. What kind of lines are they?',
          bn: 'কোণ গবেষণাগারে দুটি রেল লাইন কখনো মিলে না এবং দূরত্ব একই থাকে। '
              'এগুলো কী ধরনের রেখা?',
        ),
        answer: 'parallel lines',
        enHint: 'Lines that never meet are parallel.',
      ),
      (
        prompt: const LocalizedText(
          en: 'Two roads cross at a junction. What kind of lines are they?',
          bn: 'দুটি রাস্তা একটি মোড়ে ছেদ করে। এগুলো কী ধরনের রেখা?',
        ),
        answer: 'intersecting lines',
        enHint: 'Lines that cross are intersecting.',
      ),
      (
        prompt: const LocalizedText(
          en: 'A ruler edge goes endlessly in both directions with no bend. '
              'What is this figure called?',
          bn: 'একটি রুলারের ধার দুই দিকে অসীমভাবে চলে, কোনো বাঁক নেই। '
              'এই চিত্রকে কী বলে?',
        ),
        answer: 'straight line',
        enHint: 'A straight path with no endpoints named is a straight line.',
      ),
      (
        prompt: const LocalizedText(
          en: 'The rim of a round plate bends smoothly. What kind of line '
              'is that path?',
          bn: 'গোল প্লেটের কিনারা মসৃণভাবে বাঁকে। সেই পথ কী ধরনের রেখা?',
        ),
        answer: 'curved line',
        enHint: 'A path that bends is a curved line.',
      ),
    ];
    final pick = items[rng.nextInt(0, items.length - 1)];
    final allAnswers = [
      'parallel lines',
      'intersecting lines',
      'straight line',
      'curved line',
    ];
    final choices = rng.shuffled(allAnswers);
    final bnLabels = {
      'parallel lines': 'সমান্তরাল রেখা',
      'intersecting lines': 'ছেদক রেখা',
      'straight line': 'সরলরেখা',
      'curved line': 'বক্ররেখা',
    };

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: pick.prompt,
      correctAnswer: pick.answer,
      choices: choices,
      hints: [
        LocalizedText(
            en: pick.enHint, bn: 'বর্ণনাটি মিলিয়ে সঠিক রেখার নাম বেছে নাও।'),
        const LocalizedText(
          en: 'Match the description to the definition you learned.',
          bn: 'বর্ণনার সাথে শেখা সংজ্ঞা মিলিয়ে দেখো।',
        ),
        LocalizedText(
          en: 'The answer is ${pick.answer}.',
          bn: 'উত্তর ${bnLabels[pick.answer]}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'By definition, the figure is ${pick.answer}.',
        bn: 'সংজ্ঞা অনুসারে চিত্রটি ${bnLabels[pick.answer]}।',
      ),
      presentation: {
        'answer': pick.answer,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
      ],
    );
  }
}

/// GEO.RAYS_SEGMENTS: distinguish ray, line segment, and line.
class GeoRaysSegmentsGenerator implements QuestionGenerator {
  const GeoRaysSegmentsGenerator();

  @override
  String get id => 'GEO.RAYS_SEGMENTS';
  @override
  String get skillId => 'GEO.RAYS_SEGMENTS';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 337 + level);
    final items = <({LocalizedText prompt, String answer})>[
      (
        prompt: const LocalizedText(
          en: 'A figure starts at point A and goes forever through point B. '
              'What is it?',
          bn: 'একটি চিত্র A বিন্দু থেকে শুরু হয়ে B বিন্দু দিয়ে অসীম দূরে যায়। '
              'এটি কী?',
        ),
        answer: 'ray',
      ),
      (
        prompt: const LocalizedText(
          en: 'A figure joins point P to point Q and stops at both ends. '
              'What is it?',
          bn: 'একটি চিত্র P বিন্দু থেকে Q বিন্দু পর্যন্ত যুক্ত এবং দুই প্রান্তে থেমে যায়। '
              'এটি কী?',
        ),
        answer: 'line segment',
      ),
      (
        prompt: const LocalizedText(
          en: 'A figure passes through points M and N and continues forever '
              'in both directions. What is it?',
          bn: 'একটি চিত্র M ও N বিন্দু দিয়ে যায় এবং দুই দিকে অসীমভাবে চলে। '
              'এটি কী?',
        ),
        answer: 'line',
      ),
      (
        prompt: const LocalizedText(
          en: 'Which figure has exactly one endpoint?',
          bn: 'কোন চিত্রের ঠিক একটি প্রান্তবিন্দু আছে?',
        ),
        answer: 'ray',
      ),
      (
        prompt: const LocalizedText(
          en: 'Which figure has exactly two endpoints?',
          bn: 'কোন চিত্রের ঠিক দুটি প্রান্তবিন্দু আছে?',
        ),
        answer: 'line segment',
      ),
    ];
    final pick = items[rng.nextInt(0, items.length - 1)];
    final choices = rng.shuffled(['ray', 'line segment', 'line']);
    final bnLabels = {
      'ray': 'রশ্মি',
      'line segment': 'রেখাংশ',
      'line': 'রেখা',
    };

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: pick.prompt,
      correctAnswer: pick.answer,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'A line has no endpoints. A ray has one. A segment has two.',
          bn: 'রেখার কোনো প্রান্তবিন্দু নেই। রশ্মির একটি। রেখাংশের দুটি।',
        ),
        const LocalizedText(
          en: 'Read how many ends are named in the story.',
          bn: 'গল্পে কয়টি প্রান্তের নাম আছে পড়ো।',
        ),
        LocalizedText(
          en: 'The figure is a ${pick.answer}.',
          bn: 'চিত্রটি একটি ${bnLabels[pick.answer]}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Endpoint count identifies a ${pick.answer}.',
        bn: 'প্রান্তবিন্দুর সংখ্যা বলে এটি ${bnLabels[pick.answer]}।',
      ),
      presentation: {
        'answer': pick.answer,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
      ],
    );
  }
}

/// GEO.ANGLE_IDENTIFY: name an angle / count arms / vertex idea.
class GeoAngleIdentifyGenerator implements QuestionGenerator {
  const GeoAngleIdentifyGenerator();

  @override
  String get id => 'GEO.ANGLE_IDENTIFY';
  @override
  String get skillId => 'GEO.ANGLE_IDENTIFY';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 347 + level);
    final mode = rng.nextInt(0, 2);

    if (mode == 0) {
      final letters = rng.shuffled(['A', 'B', 'C', 'D', 'E']);
      final vertex = letters[0];
      final arm1 = letters[1];
      final arm2 = letters[2];
      final correct = '∠$arm1$vertex$arm2';
      final distractors = <String>{
        '∠$vertex$arm1$arm2',
        '∠$arm1$arm2$vertex',
        '∠$arm2$arm1$vertex',
      }..remove(correct);
      while (distractors.length < 3) {
        distractors.add('∠${letters[3]}$vertex${letters[4]}');
      }
      final choices = rng.shuffled([correct, ...distractors.take(3)]);
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Rays $vertex$arm1 and $vertex$arm2 meet at $vertex. '
              'Which name correctly marks the angle?',
          bn: '$vertex$arm1 ও $vertex$arm2 রশ্মি $vertex-এ মিলেছে। '
              'কোণটির সঠিক নাম কোনটি?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'The middle letter of an angle name is the vertex.',
            bn: 'কোণের নামের মাঝের অক্ষরটি শীর্ষবিন্দু।',
          ),
          LocalizedText(
            en: 'Vertex is $vertex, so it must sit in the middle.',
            bn: 'শীর্ষবিন্দু $vertex, তাই এটি মাঝে থাকবে।',
          ),
          LocalizedText(
            en: 'A correct name is $correct.',
            bn: 'একটি সঠিক নাম $correct।',
          ),
        ],
        explanation: LocalizedText(
          en: 'With vertex $vertex, write ∠$arm1$vertex$arm2 '
              '(or ∠$arm2$vertex$arm1).',
          bn: 'শীর্ষবিন্দু $vertex হলে লেখো ∠$arm1$vertex$arm2 '
              '(বা ∠$arm2$vertex$arm1)।',
        ),
        presentation: {
          'mode': 'name',
          'vertex': vertex,
          'arm1': arm1,
          'arm2': arm2,
          'choiceValues': choices,
        },
      );
    }

    if (mode == 1) {
      final correct = '2';
      final choices = rng.shuffled(['1', '2', '3', '4']);
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: const LocalizedText(
          en: 'How many arms (rays) form one angle?',
          bn: 'একটি কোণ গঠনে কয়টি বাহু (রশ্মি) লাগে?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'An angle is made where two rays share an endpoint.',
            bn: 'দুটি রশ্মি এক প্রান্তবিন্দু ভাগ করলে কোণ হয়।',
          ),
          const LocalizedText(
            en: 'Those two rays are the arms of the angle.',
            bn: 'সেই দুটি রশ্মিই কোণের বাহু।',
          ),
          const LocalizedText(
            en: 'So an angle has 2 arms.',
            bn: 'তাই একটি কোণের ২টি বাহু।',
          ),
        ],
        explanation: const LocalizedText(
          en: 'One angle = 2 arms + 1 vertex.',
          bn: 'একটি কোণ = ২ বাহু + ১ শীর্ষবিন্দু।',
        ),
        presentation: {
          'mode': 'arms',
          'answer': 2,
          'choiceValues': choices,
        },
        localizedChoices: [
          for (final c in choices) LocalizedText(en: c, bn: _bn(c)),
        ],
      );
    }

    final correct = 'vertex';
    final choices = rng.shuffled(['vertex', 'arm', 'centre', 'side']);
    final bnLabels = {
      'vertex': 'শীর্ষবিন্দু',
      'arm': 'বাহু',
      'centre': 'কেন্দ্র',
      'side': 'বাহুপথ',
    };
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: const LocalizedText(
        en: 'The common endpoint where two arms of an angle meet is called '
            'the…',
        bn: 'কোণের দুটি বাহু যে সাধারণ প্রান্তবিন্দুতে মিলে, তাকে বলে…',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'It is the corner point of the angle.',
          bn: 'এটি কোণের কোণার বিন্দু।',
        ),
        const LocalizedText(
          en: 'In ∠ABC, that point is B.',
          bn: '∠ABC-তে সেই বিন্দু B।',
        ),
        LocalizedText(
          en: 'It is called the $correct.',
          bn: 'একে ${bnLabels[correct]} বলে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The shared endpoint is the $correct.',
        bn: 'যৌথ প্রান্তবিন্দুই ${bnLabels[correct]}।',
      ),
      presentation: {
        'mode': 'vertex_word',
        'answer': correct,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
      ],
    );
  }
}

/// GEO.ANGLE_TYPES: acute / right / obtuse / straight.
class GeoAngleTypesGenerator implements QuestionGenerator {
  const GeoAngleTypesGenerator();

  @override
  String get id => 'GEO.ANGLE_TYPES';
  @override
  String get skillId => 'GEO.ANGLE_TYPES';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 349 + level);
    final catalogue = <({int degrees, String typeEn, String typeBn})>[
      (degrees: 30, typeEn: 'acute', typeBn: 'সূক্ষ্ম'),
      (degrees: 45, typeEn: 'acute', typeBn: 'সূক্ষ্ম'),
      (degrees: 60, typeEn: 'acute', typeBn: 'সূক্ষ্ম'),
      (degrees: 90, typeEn: 'right', typeBn: 'সমকোণ'),
      (degrees: 120, typeEn: 'obtuse', typeBn: 'স্থূল'),
      (degrees: 135, typeEn: 'obtuse', typeBn: 'স্থূল'),
      (degrees: 150, typeEn: 'obtuse', typeBn: 'স্থূল'),
      (degrees: 180, typeEn: 'straight', typeBn: 'সরলকোণ'),
    ];
    final filtered = level == 1
        ? catalogue.where((c) => c.degrees <= 90).toList()
        : catalogue;
    final pick = filtered[rng.nextInt(0, filtered.length - 1)];
    final typeChoices = level == 1
        ? ['acute', 'right', 'obtuse']
        : ['acute', 'right', 'obtuse', 'straight'];
    final choices = rng.shuffled(typeChoices);
    // Ensure correct is among choices.
    if (!choices.contains(pick.typeEn)) {
      choices[0] = pick.typeEn;
    }
    final bnLabels = {
      'acute': 'সূক্ষ্ম কোণ',
      'right': 'সমকোণ',
      'obtuse': 'স্থূল কোণ',
      'straight': 'সরলকোণ',
    };

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A laboratory angle measures ${pick.degrees}°. What type is it?',
        bn: 'গবেষণাগারের একটি কোণ ${_bn(pick.degrees)}°। এটি কী ধরনের কোণ?',
      ),
      correctAnswer: pick.typeEn,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Acute < 90°, right = 90°, obtuse > 90° and < 180°, '
              'straight = 180°.',
          bn: 'সূক্ষ্ম < ৯০°, সমকোণ = ৯০°, স্থূল > ৯০° ও < ১৮০°, '
              'সরলকোণ = ১৮০°।',
        ),
        LocalizedText(
          en: 'Compare ${pick.degrees}° with 90° and 180°.',
          bn: '${_bn(pick.degrees)}°-কে ৯০° ও ১৮০°-এর সাথে তুলনা করো।',
        ),
        LocalizedText(
          en: 'It is a ${pick.typeEn} angle.',
          bn: 'এটি ${pick.typeBn} কোণ।',
        ),
      ],
      explanation: LocalizedText(
        en: '${pick.degrees}° is a ${pick.typeEn} angle.',
        bn: '${_bn(pick.degrees)}° হলো ${pick.typeBn} কোণ।',
      ),
      presentation: {
        'degrees': pick.degrees,
        'type': pick.typeEn,
        'choiceValues': choices,
      },
      localizedChoices: [
        for (final c in choices) LocalizedText(en: c, bn: bnLabels[c]!),
      ],
    );
  }
}

/// Chapter 13 guardian: mix of GEO skills.
class Chapter13GuardianGenerator implements QuestionGenerator {
  const Chapter13GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    GeoLinesGenerator(),
    GeoRaysSegmentsGenerator(),
    GeoAngleIdentifyGenerator(),
    GeoAngleTypesGenerator(),
  ];

  @override
  String get id => 'GEO.GUARDIAN';
  @override
  String get skillId => 'GEO.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
