import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/data/repositories/asset_curriculum_repository.dart';
import 'package:mathquest_bangladesh/domain/generators/generator_registry_factory.dart';

/// Curriculum content validation (SRS 31: validate all loaded curriculum
/// content; SRS 2: 14-chapter structure).
void main() {
  AssetCurriculumRepository repo() => AssetCurriculumRepository(
        bundleLoader: (path) async => File(path).readAsString(),
      );

  test('loads exactly 14 chapters in sequence with valid prerequisites',
      () async {
    final chapters = await repo().loadChapters();
    expect(chapters.length, 14);
    for (var i = 0; i < chapters.length; i++) {
      expect(chapters[i].sequence, i + 1);
      expect(chapters[i].skillIds, isNotEmpty);
      expect(chapters[i].contentVersion, isNotEmpty);
    }
    expect(chapters.first.prerequisiteChapterIds, isEmpty);
    for (final c in chapters.skip(1)) {
      expect(c.prerequisiteChapterIds, isNotEmpty);
    }
  });

  test('chapter 1 lessons load and reference known generators', () async {
    final lessons = await repo().loadLessons('chapter_01');
    expect(lessons.length, 9);
    const knownGenerators = {
      'NUM.PLACE_VALUE',
      'NUM.READ_WRITE',
      'NUM.FACE_VALUE',
      'NUM.COMPARE',
      'NUM.EXPANDED',
      'NUM.SEQUENCE',
      'NUM.ORDER',
      'NUM.PRED_SUCC',
      'NUM.GUARDIAN',
    };
    for (final lesson in lessons) {
      expect(knownGenerators, contains(lesson.generatorId));
      expect(lesson.title.bn, isNotEmpty);
      expect(lesson.title.en, isNotEmpty);
      expect(lesson.story.bn, isNotEmpty);
      expect(lesson.concept.bn, isNotEmpty);
      expect(lesson.totalQuestions, greaterThan(0));
    }
  });

  test('chapters 2-4 have 6 lessons each with registered generators', () async {
    final registry = buildGeneratorRegistry();
    for (final chapterId in ['chapter_02', 'chapter_03', 'chapter_04']) {
      final lessons = await repo().loadLessons(chapterId);
      expect(lessons.length, 6, reason: '$chapterId lesson count');
      for (final lesson in lessons) {
        expect(registry.byId(lesson.generatorId), isNotNull,
            reason: '$chapterId: unregistered generator '
                '${lesson.generatorId}');
        expect(lesson.title.bn, isNotEmpty);
        expect(lesson.title.en, isNotEmpty);
        expect(lesson.story.bn, isNotEmpty);
        expect(lesson.story.en, isNotEmpty);
        expect(lesson.concept.bn, isNotEmpty);
        expect(lesson.concept.en, isNotEmpty);
        expect(lesson.totalQuestions, greaterThan(0));
      }
      // Final lesson is the guardian assessment (mastery-only).
      final guardian = lessons.last;
      expect(guardian.generatorId, endsWith('.GUARDIAN'));
      expect(guardian.guidedCount, 0);
      expect(guardian.masteryCount, greaterThanOrEqualTo(10));
    }
  });

  test('chapters 5-7 have 5 lessons each with registered generators', () async {
    final registry = buildGeneratorRegistry();
    for (final entry in {
      'chapter_05': 'OPS.GUARDIAN',
      'chapter_06': 'SYM.GUARDIAN',
      'chapter_07': 'FAC.GUARDIAN',
    }.entries) {
      final lessons = await repo().loadLessons(entry.key);
      expect(lessons.length, 5, reason: '${entry.key} lesson count');
      for (final lesson in lessons) {
        expect(registry.byId(lesson.generatorId), isNotNull,
            reason: '${entry.key}: unregistered ${lesson.generatorId}');
        expect(lesson.title.bn, isNotEmpty);
        expect(lesson.title.en, isNotEmpty);
        expect(lesson.story.bn, isNotEmpty);
        expect(lesson.story.en, isNotEmpty);
        expect(lesson.concept.bn, isNotEmpty);
        expect(lesson.concept.en, isNotEmpty);
        expect(lesson.totalQuestions, greaterThan(0));
      }
      final guardian = lessons.last;
      expect(guardian.generatorId, entry.value);
      expect(guardian.guidedCount, 0);
      expect(guardian.masteryCount, greaterThanOrEqualTo(10));
    }
  });

  test('chapter 8 has 6 lessons with registered generators', () async {
    final registry = buildGeneratorRegistry();
    final lessons = await repo().loadLessons('chapter_08');
    expect(lessons.length, 6);
    for (final lesson in lessons) {
      expect(registry.byId(lesson.generatorId), isNotNull,
          reason: 'chapter_08: unregistered ${lesson.generatorId}');
      expect(lesson.title.bn, isNotEmpty);
      expect(lesson.title.en, isNotEmpty);
      expect(lesson.story.bn, isNotEmpty);
      expect(lesson.story.en, isNotEmpty);
      expect(lesson.concept.bn, isNotEmpty);
      expect(lesson.concept.en, isNotEmpty);
      expect(lesson.totalQuestions, greaterThan(0));
    }
    final guardian = lessons.last;
    expect(guardian.generatorId, 'FRAC.GUARDIAN');
    expect(guardian.guidedCount, 0);
    expect(guardian.masteryCount, greaterThanOrEqualTo(10));
  });

  test('chapters 9-11 have 6 lessons each with registered generators',
      () async {
    final registry = buildGeneratorRegistry();
    for (final entry in {
      'chapter_09': 'DEC.GUARDIAN',
      'chapter_10': 'MEA.GUARDIAN',
      'chapter_11': 'TIME.GUARDIAN',
    }.entries) {
      final lessons = await repo().loadLessons(entry.key);
      expect(lessons.length, 6, reason: '${entry.key} lesson count');
      for (final lesson in lessons) {
        expect(registry.byId(lesson.generatorId), isNotNull,
            reason: '${entry.key}: unregistered ${lesson.generatorId}');
        expect(lesson.title.bn, isNotEmpty);
        expect(lesson.title.en, isNotEmpty);
        expect(lesson.story.bn, isNotEmpty);
        expect(lesson.story.en, isNotEmpty);
        expect(lesson.concept.bn, isNotEmpty);
        expect(lesson.concept.en, isNotEmpty);
        expect(lesson.totalQuestions, greaterThan(0));
      }
      final guardian = lessons.last;
      expect(guardian.generatorId, entry.value);
      expect(guardian.guidedCount, 0);
      expect(guardian.masteryCount, greaterThanOrEqualTo(10));
    }
  });

  test('chapters 12-14 have 5 lessons each with registered generators',
      () async {
    final registry = buildGeneratorRegistry();
    for (final entry in {
      'chapter_12': 'DATA.GUARDIAN',
      'chapter_13': 'GEO.GUARDIAN',
      'chapter_14': 'TRI.GUARDIAN',
    }.entries) {
      final lessons = await repo().loadLessons(entry.key);
      expect(lessons.length, 5, reason: '${entry.key} lesson count');
      for (final lesson in lessons) {
        expect(registry.byId(lesson.generatorId), isNotNull,
            reason: '${entry.key}: unregistered ${lesson.generatorId}');
        expect(lesson.title.bn, isNotEmpty);
        expect(lesson.title.en, isNotEmpty);
        expect(lesson.story.bn, isNotEmpty);
        expect(lesson.story.en, isNotEmpty);
        expect(lesson.concept.bn, isNotEmpty);
        expect(lesson.concept.en, isNotEmpty);
        expect(lesson.totalQuestions, greaterThan(0));
      }
      final guardian = lessons.last;
      expect(guardian.generatorId, entry.value);
      expect(guardian.guidedCount, 0);
      expect(guardian.masteryCount, greaterThanOrEqualTo(10));
    }
  });

  test('every lesson id in chapters.json has a matching lesson definition',
      () async {
    final chapters = await repo().loadChapters();
    for (final chapter in chapters.where((c) => c.playable)) {
      final lessons = await repo().loadLessons(chapter.id);
      final ids = lessons.map((l) => l.id).toSet();
      expect(ids.length, lessons.length,
          reason: '${chapter.id}: duplicate lesson ids');
      for (final id in chapter.lessonIds) {
        expect(ids, contains(id),
            reason: '${chapter.id}: $id declared but not defined');
      }
    }
  });

  test('unknown chapter ids return empty lesson lists gracefully', () async {
    final lessons = await repo().loadLessons('chapter_99');
    expect(lessons, isEmpty);
  });
}
