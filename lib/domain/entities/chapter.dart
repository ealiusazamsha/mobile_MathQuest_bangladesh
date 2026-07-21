/// Curriculum chapter / game region (SRS 26.2).
class Chapter {
  const Chapter({
    required this.id,
    required this.sequence,
    required this.titleKey,
    required this.regionKey,
    required this.regionTheme,
    required this.prerequisiteChapterIds,
    required this.skillIds,
    required this.lessonIds,
    required this.assessmentId,
    required this.playable,
    required this.contentVersion,
  });

  factory Chapter.fromMap(Map<String, dynamic> map) => Chapter(
        id: map['id'] as String,
        sequence: map['sequence'] as int,
        titleKey: map['titleKey'] as String,
        regionKey: map['regionKey'] as String,
        regionTheme: map['regionTheme'] as String,
        prerequisiteChapterIds:
            (map['prerequisiteChapterIds'] as List).cast<String>(),
        skillIds: (map['skillIds'] as List).cast<String>(),
        lessonIds: (map['lessonIds'] as List).cast<String>(),
        assessmentId: map['assessmentId'] as String,
        playable: map['playable'] as bool? ?? false,
        contentVersion: map['contentVersion'] as String,
      );

  final String id;
  final int sequence;
  final String titleKey;
  final String regionKey;
  final String regionTheme;
  final List<String> prerequisiteChapterIds;
  final List<String> skillIds;
  final List<String> lessonIds;
  final String assessmentId;
  final bool playable;
  final String contentVersion;
}
