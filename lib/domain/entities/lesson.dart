import 'localized_text.dart';

/// A single lesson inside a chapter (SRS 10.3, 12).
class Lesson {
  const Lesson({
    required this.id,
    required this.sequence,
    required this.skillIds,
    required this.title,
    required this.story,
    required this.concept,
    required this.activityType,
    required this.generatorId,
    required this.guidedCount,
    required this.practiceCount,
    required this.masteryCount,
  });

  factory Lesson.fromMap(Map<String, dynamic> map) => Lesson(
        id: map['id'] as String,
        sequence: map['sequence'] as int,
        skillIds: (map['skillIds'] as List).cast<String>(),
        title: LocalizedText.fromMap(map['title'] as Map<String, dynamic>),
        story: LocalizedText.fromMap(map['story'] as Map<String, dynamic>),
        concept: LocalizedText.fromMap(map['concept'] as Map<String, dynamic>),
        activityType: map['activityType'] as String,
        generatorId: map['generatorId'] as String,
        guidedCount: map['guidedCount'] as int? ?? 2,
        practiceCount: map['practiceCount'] as int? ?? 5,
        masteryCount: map['masteryCount'] as int? ?? 4,
      );

  final String id;
  final int sequence;
  final List<String> skillIds;
  final LocalizedText title;
  final LocalizedText story;
  final LocalizedText concept;
  final String activityType;
  final String generatorId;
  final int guidedCount;
  final int practiceCount;
  final int masteryCount;

  int get totalQuestions => guidedCount + practiceCount + masteryCount;
}
