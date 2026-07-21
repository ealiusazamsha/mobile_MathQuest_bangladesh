import 'dart:convert';

import 'package:flutter/services.dart';

class StorySegment {
  const StorySegment({
    required this.id,
    required this.trigger,
    required this.speaker,
    required this.text,
    required this.audioAsset,
    this.captionRequired = true,
  });

  final String id;
  final String trigger;
  final String speaker;
  final String text;
  final String audioAsset;
  final bool captionRequired;

  factory StorySegment.fromJson(Map<String, dynamic> j) => StorySegment(
        id: j['id'] as String,
        trigger: j['trigger'] as String,
        speaker: j['speaker'] as String? ?? 'guide',
        text: j['text'] as String,
        audioAsset: j['audioAsset'] as String? ?? '',
        captionRequired: j['captionRequired'] as bool? ?? true,
      );
}

class ChapterStory {
  const ChapterStory({
    required this.chapterId,
    required this.segments,
  });

  final int chapterId;
  final List<StorySegment> segments;

  StorySegment? byTrigger(String trigger) {
    for (final s in segments) {
      if (s.trigger == trigger) return s;
    }
    return null;
  }

  factory ChapterStory.fromJson(Map<String, dynamic> j) => ChapterStory(
        chapterId: j['chapterId'] as int,
        segments: (j['segments'] as List)
            .map((e) => StorySegment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class StoryCatalog {
  static Future<ChapterStory> load(int chapter, String lang) async {
    final code = lang == 'bn' ? 'bn' : 'en';
    final id = chapter.toString().padLeft(2, '0');
    final raw = await rootBundle
        .loadString('assets/stories/$code/chapter_${id}_story.json');
    return ChapterStory.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<List<ChapterStory>> loadAll(String lang) async {
    final out = <ChapterStory>[];
    for (var i = 1; i <= 14; i++) {
      out.add(await load(i, lang));
    }
    return out;
  }
}

/// Guide character — original Resilient Solutions IP.
class GuideCharacter {
  static const englishName = 'Nodi';
  static const banglaName = 'নদী';
  static const purpose =
      'Friendly female guide who welcomes learners, narrates maths adventures, and encourages mastery.';
  static const ownership = '© 2026 Resilient Solutions. All rights reserved.';
}
