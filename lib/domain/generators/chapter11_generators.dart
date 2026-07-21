import '../../core/utilities/bangla_digits.dart';
import '../../core/utilities/seeded_random.dart';
import '../entities/generated_question.dart';
import '../entities/localized_text.dart';
import 'question_generator.dart';

/// Chapter 11 — Time (Time City, SRS 11.11).
/// Curriculum wording: Pending academic validation.

String _bn(Object v) => BanglaDigits.toBangla(v.toString());

String _fmtTime(int hour, int minute) {
  final h = hour == 0 ? 12 : hour;
  return '$h:${minute.toString().padLeft(2, '0')}';
}

String _fmtTimeBn(int hour, int minute) => _bn(_fmtTime(hour, minute));

int _toMinutes(int hour12, int minute) => ((hour12 % 12) * 60) + minute;

/// TIME.READ_CLOCK: read an analog clock (clock_face activity).
class TimeReadClockGenerator implements QuestionGenerator {
  const TimeReadClockGenerator();

  @override
  String get id => 'TIME.READ_CLOCK';
  @override
  String get skillId => 'TIME.READ_CLOCK';
  @override
  String get questionType => 'clock_face';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 271 + level);
    final hour = rng.nextInt(1, 12);
    final minuteStep = level == 1 ? 15 : (level == 2 ? 5 : 1);
    final minute = (rng.nextInt(0, (60 ~/ minuteStep) - 1) * minuteStep) % 60;
    final correct = _fmtTime(hour, minute);

    final distractorSet = <String>{correct};
    while (distractorSet.length < 4) {
      final dh = rng.nextInt(1, 12);
      final dm = (rng.nextInt(0, (60 ~/ minuteStep) - 1) * minuteStep) % 60;
      distractorSet.add(_fmtTime(dh, dm));
    }
    final choiceValues = rng.shuffled(distractorSet.toList());

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Look at the clock in Time City. What time does it show?',
        bn: 'সময় নগরীর ঘড়িটি দেখো। এটি কত বাজে?',
      ),
      correctAnswer: correct,
      choices: choiceValues,
      hints: [
        const LocalizedText(
          en: 'The short hand shows the hour. The long hand shows the minutes.',
          bn: 'ছোট কাঁটা ঘণ্টা দেখায়। লম্বা কাঁটা মিনিট দেখায়।',
        ),
        LocalizedText(
          en: 'The short hand is near $hour. Count minutes by the long hand.',
          bn: 'ছোট কাঁটা ${_bn(hour)}-এর কাছে। লম্বা কাঁটা দিয়ে মিনিট গোনো।',
        ),
        LocalizedText(
          en: 'The time is $correct.',
          bn: 'সময় ${_fmtTimeBn(hour, minute)}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'Hour hand near $hour and minute hand at $minute means $correct.',
        bn: 'ঘণ্টা কাঁটা ${_bn(hour)}-এর কাছে ও মিনিট কাঁটা ${_bn(minute)}-এ '
            'মানে ${_fmtTimeBn(hour, minute)}।',
      ),
      presentation: {
        'hour': hour,
        'minute': minute,
        'choiceValues': choiceValues,
      },
      localizedChoices: [
        for (final t in choiceValues)
          LocalizedText(en: t, bn: BanglaDigits.toBangla(t)),
      ],
    );
  }
}

/// TIME.AM_PM: decide morning or afternoon/evening.
class TimeAmPmGenerator implements QuestionGenerator {
  const TimeAmPmGenerator();

  @override
  String get id => 'TIME.AM_PM';
  @override
  String get skillId => 'TIME.AM_PM';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 277 + level);
    final stories = <({LocalizedText prompt, String answer})>[
      (
        prompt: const LocalizedText(
          en: 'Rahim eats breakfast at 7:30. Is this a.m. or p.m.?',
          bn: 'রাহিম সকাল ৭:৩০-এ নাস্তা খায়। এটি a.m. নাকি p.m.?',
        ),
        answer: 'a.m.',
      ),
      (
        prompt: const LocalizedText(
          en: 'School ends at 1:15 in the afternoon. Is this a.m. or p.m.?',
          bn: 'স্কুল দুপুর ১:১৫-এ ছুটি হয়। এটি a.m. নাকি p.m.?',
        ),
        answer: 'p.m.',
      ),
      (
        prompt: const LocalizedText(
          en: 'Fatema wakes up at 6:00 to pray Fajr. Is this a.m. or p.m.?',
          bn: 'ফাতেমা ফজরের নামাজের জন্য সকাল ৬:০০-এ ঘুম থেকে ওঠে। '
              'এটি a.m. নাকি p.m.?',
        ),
        answer: 'a.m.',
      ),
      (
        prompt: const LocalizedText(
          en: 'Karim watches television at 8:00 at night. Is this a.m. or p.m.?',
          bn: 'করিম রাত ৮:০০-এ টেলিভিশন দেখে। এটি a.m. নাকি p.m.?',
        ),
        answer: 'p.m.',
      ),
      (
        prompt: const LocalizedText(
          en: 'Ayesha has lunch at 12:30 after morning class. '
              'Is this a.m. or p.m.?',
          bn: 'আয়েশা সকালের ক্লাসের পর দুপুর ১২:৩০-এ দুপুরের খাবার খায়। '
              'এটি a.m. নাকি p.m.?',
        ),
        answer: 'p.m.',
      ),
      (
        prompt: const LocalizedText(
          en: 'The fish market opens at 5:00 before sunrise. '
              'Is this a.m. or p.m.?',
          bn: 'মাছের বাজার সূর্যোদয়ের আগে সকাল ৫:০০-এ খোলে। '
              'এটি a.m. নাকি p.m.?',
        ),
        answer: 'a.m.',
      ),
    ];
    final pick = stories[rng.nextInt(0, stories.length - 1)];
    final choices = ['a.m.', 'p.m.'];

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
          en: 'a.m. is before midday. p.m. is after midday.',
          bn: 'a.m. মানে দুপুরের আগে। p.m. মানে দুপুরের পরে।',
        ),
        const LocalizedText(
          en: 'Morning and dawn are a.m. Afternoon, evening and night are p.m.',
          bn: 'সকাল ও ভোর a.m.। দুপুর, সন্ধ্যা ও রাত p.m.।',
        ),
        LocalizedText(
          en: 'The correct choice is ${pick.answer}.',
          bn: 'সঠিক উত্তর ${pick.answer}।',
        ),
      ],
      explanation: LocalizedText(
        en: 'The story happens ${pick.answer == 'a.m.' ? 'before' : 'after'} '
            'midday, so the answer is ${pick.answer}.',
        bn: 'গল্পটি দুপুরের ${pick.answer == 'a.m.' ? 'আগে' : 'পরে'} ঘটে, '
            'তাই উত্তর ${pick.answer}।',
      ),
      presentation: {
        'period': pick.answer,
        'choiceValues': choices,
      },
    );
  }
}

/// TIME.DURATION: find elapsed time in minutes.
class TimeDurationGenerator implements QuestionGenerator {
  const TimeDurationGenerator();

  @override
  String get id => 'TIME.DURATION';
  @override
  String get skillId => 'TIME.DURATION';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 281 + level);
    // Keep the trip within a single 12-hour face (no wrap past 12:00).
    final startHour = rng.nextInt(1, 8);
    final startMin = level == 1
        ? rng.pick([0, 15, 30, 45])
        : (level == 2 ? rng.nextInt(0, 11) * 5 : rng.nextInt(0, 50));
    final startTotal = _toMinutes(startHour, startMin);
    final maxDuration = (12 * 60) - startTotal - 1;
    var duration = level == 1
        ? rng.pick([15, 30, 45, 60])
        : (level == 2 ? rng.nextInt(2, 8) * 10 : rng.nextInt(20, 90));
    if (duration > maxDuration) {
      duration = maxDuration < 15 ? 15 : (maxDuration ~/ 15) * 15;
      if (duration < 1) duration = 1;
      if (duration > maxDuration) duration = maxDuration;
    }
    final endTotal = startTotal + duration;
    final endHourRaw = endTotal ~/ 60;
    final endHourDisplay = endHourRaw == 0 ? 12 : endHourRaw;
    final endMin = endTotal % 60;
    final startLabel = _fmtTime(startHour, startMin);
    final endLabel = _fmtTime(endHourDisplay, endMin);

    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A bus leaves at $startLabel and arrives at $endLabel '
            '(same half of the day). How many minutes does the trip take?',
        bn: 'একটি বাস ${_fmtTimeBn(startHour, startMin)}-এ ছেড়ে যায় এবং '
            '${_fmtTimeBn(endHourDisplay, endMin)}-এ পৌঁছায় '
            '(দিনের একই ভাগে)। যাত্রা কত মিনিট লাগে?',
      ),
      correctAnswer: duration.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Change both times into minutes past 12, then subtract.',
          bn: 'দুটি সময়কে ১২-এর পরের মিনিটে বদলাও, তারপর বিয়োগ করো।',
        ),
        LocalizedText(
          en: 'Number sentence: minutes of $endLabel − minutes of $startLabel.',
          bn: 'গাণিতিক বাক্য: $endLabel-এর মিনিট − $startLabel-এর মিনিট।',
        ),
        LocalizedText(
          en: 'The trip takes $duration minutes.',
          bn: 'যাত্রা ${_bn(duration)} মিনিট লাগে।',
        ),
      ],
      explanation: LocalizedText(
        en: 'From $startLabel to $endLabel is $duration minutes.',
        bn: '$startLabel থেকে $endLabel পর্যন্ত ${_bn(duration)} মিনিট।',
      ),
      presentation: {
        'startHour': startHour,
        'startMinute': startMin,
        'endHour': endHourDisplay,
        'endMinute': endMin,
        'durationMinutes': duration,
      },
    );
  }
}

/// TIME.CALENDAR: days in a week / month counting.
class TimeCalendarGenerator implements QuestionGenerator {
  const TimeCalendarGenerator();

  @override
  String get id => 'TIME.CALENDAR';
  @override
  String get skillId => 'TIME.CALENDAR';
  @override
  String get questionType => 'choose_answer';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 283 + level);
    final mode = rng.nextInt(0, 2);

    if (mode == 0) {
      // Days from today to a later weekday within one week.
      final daysAhead = rng.nextInt(1, level == 1 ? 4 : 6);
      final weekdaysEn = [
        'Saturday',
        'Sunday',
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
      ];
      final weekdaysBn = [
        'শনিবার',
        'রবিবার',
        'সোমবার',
        'মঙ্গলবার',
        'বুধবার',
        'বৃহস্পতিবার',
        'শুক্রবার',
      ];
      final start = rng.nextInt(0, 6);
      final end = (start + daysAhead) % 7;
      final correct = daysAhead.toString();
      final distractors = <String>{};
      var probe = 1;
      while (distractors.length < 3) {
        final candidate = (daysAhead + probe).clamp(1, 14).toString();
        probe++;
        if (candidate != correct) distractors.add(candidate);
        if (probe > 20) {
          final fallback = (distractors.length + 1).toString();
          if (fallback != correct) distractors.add(fallback);
        }
      }
      final choices = rng.shuffled([correct, ...distractors.take(3)]);
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Today is ${weekdaysEn[start]}. How many days until '
              '${weekdaysEn[end]}?',
          bn: 'আজ ${weekdaysBn[start]}। ${weekdaysBn[end]} পর্যন্ত কত দিন?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: 'Count forward day by day from today.',
            bn: 'আজ থেকে একে একে দিন গোনো।',
          ),
          LocalizedText(
            en: 'From ${weekdaysEn[start]} count $daysAhead day(s) ahead.',
            bn: '${weekdaysBn[start]} থেকে ${_bn(daysAhead)} দিন এগিয়ে গোনো।',
          ),
          LocalizedText(
            en: 'It is $correct days later.',
            bn: '${_bn(correct)} দিন পরে।',
          ),
        ],
        explanation: LocalizedText(
          en: '${weekdaysEn[end]} is $correct days after ${weekdaysEn[start]}.',
          bn: '${weekdaysBn[end]} হলো ${weekdaysBn[start]}-এর ${_bn(correct)} '
              'দিন পরে।',
        ),
        presentation: {
          'mode': 'weekday_gap',
          'daysAhead': daysAhead,
          'start': start,
          'end': end,
          'choiceValues': choices,
        },
      );
    }

    if (mode == 1) {
      // Weeks to days.
      final weeks = rng.nextInt(1, level == 1 ? 3 : (level == 2 ? 5 : 8));
      final correctNum = weeks * 7;
      final correct = correctNum.toString();
      final distractors = <int>{
        weeks * 5,
        weeks * 6,
        weeks + 7,
        correctNum + 7,
      }..remove(correctNum);
      while (distractors.length < 3) {
        distractors.add(correctNum + distractors.length + 1);
      }
      final choiceNums = rng.shuffled([correctNum, ...distractors.take(3)]);
      final choices = choiceNums.map((n) => n.toString()).toList();
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'A school project lasts $weeks week(s). How many days is that?',
          bn: 'একটি স্কুল প্রজেক্ট ${_bn(weeks)} সপ্তাহ চলে। এটি কত দিন?',
        ),
        correctAnswer: correct,
        choices: choices,
        hints: [
          const LocalizedText(
            en: '1 week = 7 days.',
            bn: '১ সপ্তাহ = ৭ দিন।',
          ),
          LocalizedText(
            en: 'Multiply: $weeks × 7.',
            bn: 'গুণ করো: ${_bn(weeks)} × ৭।',
          ),
          LocalizedText(
            en: 'That is $correct days.',
            bn: 'এটি ${_bn(correct)} দিন।',
          ),
        ],
        explanation: LocalizedText(
          en: '$weeks × 7 = $correct days.',
          bn: '${_bn(weeks)} × ৭ = ${_bn(correct)} দিন।',
        ),
        presentation: {
          'mode': 'weeks_to_days',
          'weeks': weeks,
          'days': correctNum,
          'choiceValues': choices,
        },
      );
    }

    // Month length facts (common Class 4 knowledge).
    final months = <({String en, String bn, int days})>[
      (en: 'April', bn: 'এপ্রিল', days: 30),
      (en: 'June', bn: 'জুন', days: 30),
      (en: 'September', bn: 'সেপ্টেম্বর', days: 30),
      (en: 'November', bn: 'নভেম্বর', days: 30),
      (en: 'January', bn: 'জানুয়ারি', days: 31),
      (en: 'March', bn: 'মার্চ', days: 31),
      (en: 'July', bn: 'জুলাই', days: 31),
      (en: 'August', bn: 'আগস্ট', days: 31),
      (en: 'October', bn: 'অক্টোবর', days: 31),
      (en: 'December', bn: 'ডিসেম্বর', days: 31),
    ];
    final month = months[rng.nextInt(0, months.length - 1)];
    final correct = month.days.toString();
    final distractors = <String>{
      month.days == 30 ? '31' : '30',
      '28',
      '29',
    }..remove(correct);
    while (distractors.length < 3) {
      distractors.add(rng.nextInt(28, 31).toString());
    }
    final choices = rng.shuffled([correct, ...distractors.take(3)]);
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'How many days are there in ${month.en} (not a leap-year question)?',
        bn: '${month.bn} মাসে কত দিন আছে (অধিবর্ষের প্রশ্ন নয়)?',
      ),
      correctAnswer: correct,
      choices: choices,
      hints: [
        const LocalizedText(
          en: 'Remember: 30 days hath September, April, June and November.',
          bn: 'মনে রাখো: সেপ্টেম্বর, এপ্রিল, জুন ও নভেম্বরে ৩০ দিন।',
        ),
        LocalizedText(
          en: '${month.en} is one of the months with ${month.days} days.',
          bn: '${month.bn}-এ ${_bn(month.days)} দিন থাকে।',
        ),
        LocalizedText(
          en: '${month.en} has $correct days.',
          bn: '${month.bn}-এ ${_bn(correct)} দিন।',
        ),
      ],
      explanation: LocalizedText(
        en: '${month.en} has ${month.days} days.',
        bn: '${month.bn} মাসে ${_bn(month.days)} দিন।',
      ),
      presentation: {
        'mode': 'month_days',
        'monthEn': month.en,
        'days': month.days,
        'choiceValues': choices,
      },
    );
  }
}

/// TIME.WORD_PROBLEMS: time stories with minutes/hours.
class TimeWordProblemsGenerator implements QuestionGenerator {
  const TimeWordProblemsGenerator();

  @override
  String get id => 'TIME.WORD_PROBLEMS';
  @override
  String get skillId => 'TIME.WORD_PROBLEMS';
  @override
  String get questionType => 'numeric_entry';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) {
    final level = difficulty.clamp(1, 3);
    final rng = SeededRandom(seed * 293 + level);
    final story = rng.nextInt(0, 2);

    if (story == 0) {
      final hours = rng.nextInt(1, level == 1 ? 3 : 5);
      final answer = hours * 60;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Ayesha studies for $hours hour(s). How many minutes is that?',
          bn: 'আয়েশা ${_bn(hours)} ঘণ্টা পড়াশোনা করে। এটি কত মিনিট?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: '1 hour = 60 minutes.',
            bn: '১ ঘণ্টা = ৬০ মিনিট।',
          ),
          LocalizedText(
            en: 'Multiply: $hours × 60.',
            bn: 'গুণ করো: ${_bn(hours)} × ৬০।',
          ),
          LocalizedText(
            en: 'She studies $answer minutes.',
            bn: 'সে ${_bn(answer)} মিনিট পড়ে।',
          ),
        ],
        explanation: LocalizedText(
          en: '$hours × 60 = $answer minutes.',
          bn: '${_bn(hours)} × ৬০ = ${_bn(answer)} মিনিট।',
        ),
        presentation: {
          'mode': 'hours_to_minutes',
          'hours': hours,
          'minutes': answer,
        },
      );
    }

    if (story == 1) {
      final start = rng.nextInt(level == 1 ? 2 : 1, level == 1 ? 4 : 6) * 15;
      final extra = rng.nextInt(1, level == 1 ? 3 : 5) * 10;
      final answer = start + extra;
      return GeneratedQuestion(
        generatorId: id,
        skillId: skillId,
        questionType: questionType,
        difficulty: level,
        seed: seed,
        prompt: LocalizedText(
          en: 'Rahim walks to school for $start minutes, then waits $extra '
              'minutes for the gate to open. How many minutes does he spend '
              'altogether?',
          bn: 'রাহিম স্কুলে ${_bn(start)} মিনিট হাঁটে, তারপর গেট খুলতে '
              '${_bn(extra)} মিনিট অপেক্ষা করে। সে মোট কত মিনিট ব্যয় করে?',
        ),
        correctAnswer: answer.toString(),
        choices: const [],
        hints: [
          const LocalizedText(
            en: 'Add the walking time and the waiting time.',
            bn: 'হাঁটার সময় ও অপেক্ষার সময় যোগ করো।',
          ),
          LocalizedText(
            en: 'Number sentence: $start + $extra = ?',
            bn: 'গাণিতিক বাক্য: ${_bn(start)} + ${_bn(extra)} = ?',
          ),
          LocalizedText(
            en: 'Total = $answer minutes.',
            bn: 'মোট = ${_bn(answer)} মিনিট।',
          ),
        ],
        explanation: LocalizedText(
          en: '$start + $extra = $answer minutes.',
          bn: '${_bn(start)} + ${_bn(extra)} = ${_bn(answer)} মিনিট।',
        ),
        presentation: {
          'mode': 'add_minutes',
          'a': start,
          'b': extra,
          'minutes': answer,
        },
      );
    }

    // Finish time after a duration (answer = end hour on 12-hour clock face hour only when on the hour).
    final startHour = rng.nextInt(1, 8);
    final hoursLater = rng.nextInt(1, level == 1 ? 3 : 4);
    var endHour = startHour + hoursLater;
    if (endHour > 12) endHour -= 12;
    return GeneratedQuestion(
      generatorId: id,
      skillId: skillId,
      questionType: questionType,
      difficulty: level,
      seed: seed,
      prompt: LocalizedText(
        en: 'A cricket match starts at $startHour:00 and lasts $hoursLater '
            'hour(s). At what hour does it end? (Write the hour number only, '
            '1–12.)',
        bn: 'একটি ক্রিকেট ম্যাচ ${_bn(startHour)}:০০-এ শুরু হয় এবং '
            '${_bn(hoursLater)} ঘণ্টা চলে। কত ঘটিকায় শেষ হয়? '
            '(শুধু ঘণ্টার সংখ্যা লেখো, ১–১২।)',
      ),
      correctAnswer: endHour.toString(),
      choices: const [],
      hints: [
        const LocalizedText(
          en: 'Add the hours, then wrap past 12 if needed.',
          bn: 'ঘণ্টা যোগ করো; ১২ পেরোলে আবার ১ থেকে গোনো।',
        ),
        LocalizedText(
          en: 'Number sentence: $startHour + $hoursLater (then adjust for 12).',
          bn: 'গাণিতিক বাক্য: ${_bn(startHour)} + ${_bn(hoursLater)} '
              '(প্রয়োজনে ১২ দিয়ে সমন্বয়)।',
        ),
        LocalizedText(
          en: 'It ends at $endHour:00.',
          bn: 'এটি ${_bn(endHour)}:০০-এ শেষ হয়।',
        ),
      ],
      explanation: LocalizedText(
        en: '$startHour:00 plus $hoursLater hour(s) ends at $endHour:00.',
        bn: '${_bn(startHour)}:০০ + ${_bn(hoursLater)} ঘণ্টা = '
            '${_bn(endHour)}:০০।',
      ),
      presentation: {
        'mode': 'end_hour',
        'startHour': startHour,
        'hoursLater': hoursLater,
        'endHour': endHour,
      },
    );
  }
}

/// Chapter 11 guardian: mix of TIME skills.
class Chapter11GuardianGenerator implements QuestionGenerator {
  const Chapter11GuardianGenerator();

  static const _delegates = <QuestionGenerator>[
    TimeReadClockGenerator(),
    TimeAmPmGenerator(),
    TimeDurationGenerator(),
    TimeCalendarGenerator(),
    TimeWordProblemsGenerator(),
  ];

  @override
  String get id => 'TIME.GUARDIAN';
  @override
  String get skillId => 'TIME.GUARDIAN';
  @override
  String get questionType => 'mixed';

  @override
  GeneratedQuestion generate({required int difficulty, required int seed}) =>
      _delegates[seed % _delegates.length]
          .generate(difficulty: difficulty, seed: seed);
}
