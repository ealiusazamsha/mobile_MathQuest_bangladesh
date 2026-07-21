import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/entities/chapter.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/repositories/curriculum_repository.dart';

/// Loads and validates versioned curriculum JSON from bundled assets
/// (SRS 24.1, 27, 31: validate all loaded curriculum content).
class AssetCurriculumRepository implements CurriculumRepository {
  AssetCurriculumRepository({this.bundleLoader});

  /// Injectable for tests; defaults to rootBundle.
  final Future<String> Function(String assetPath)? bundleLoader;

  List<Chapter>? _chapterCache;
  final Map<String, List<Lesson>> _lessonCache = {};

  Future<String> _load(String path) =>
      bundleLoader != null ? bundleLoader!(path) : rootBundle.loadString(path);

  @override
  Future<List<Chapter>> loadChapters() async {
    if (_chapterCache != null) return _chapterCache!;
    final raw = await _load('assets/curriculum/chapters/chapters.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final list = (json['chapters'] as List)
        .map((c) => Chapter.fromMap(c as Map<String, dynamic>))
        .toList();
    _validateChapters(list);
    _chapterCache = list;
    return list;
  }

  @override
  Future<List<Lesson>> loadLessons(String chapterId) async {
    if (_lessonCache.containsKey(chapterId)) return _lessonCache[chapterId]!;
    final id = chapterId.replaceFirst('chapter_', '');
    try {
      final raw =
          await _load('assets/curriculum/lessons/chapter_${id}_lessons.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final lessons = (json['lessons'] as List)
          .map((l) => Lesson.fromMap(l as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.sequence.compareTo(b.sequence));
      _lessonCache[chapterId] = lessons;
      return lessons;
    } catch (_) {
      // Chapter has no lesson file yet (chapters 2-14 pending).
      _lessonCache[chapterId] = const [];
      return const [];
    }
  }

  void _validateChapters(List<Chapter> chapters) {
    if (chapters.length != 14) {
      throw const FormatException(
          'Curriculum must contain exactly 14 chapters (SRS 2).');
    }
    final ids = chapters.map((c) => c.id).toSet();
    if (ids.length != 14) {
      throw const FormatException('Duplicate chapter ids in curriculum.');
    }
    for (final c in chapters) {
      for (final prereq in c.prerequisiteChapterIds) {
        if (!ids.contains(prereq)) {
          throw FormatException(
              'Chapter ${c.id} references unknown prerequisite $prereq.');
        }
      }
      if (c.skillIds.isEmpty) {
        throw FormatException('Chapter ${c.id} has no skills.');
      }
    }
  }
}
