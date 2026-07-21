import 'localized_text.dart';

/// A fully generated, self-contained question instance (SRS 13).
///
/// Reproducible: `generatorId + difficulty + seed` always regenerates the
/// identical question.
class GeneratedQuestion {
  const GeneratedQuestion({
    required this.generatorId,
    required this.skillId,
    required this.questionType,
    required this.difficulty,
    required this.seed,
    required this.prompt,
    required this.correctAnswer,
    required this.choices,
    required this.hints,
    required this.explanation,
    required this.presentation,
    this.localizedChoices,
  });

  final String generatorId;
  final String skillId;

  /// e.g. drag_place_value, choose_comparison, build_expanded_form,
  /// complete_sequence (SRS 10.4).
  final String questionType;
  final int difficulty;
  final int seed;
  final LocalizedText prompt;

  /// Canonical correct answer, always stored with international digits.
  final String correctAnswer;

  /// Choice labels for choice-based questions; empty for free input / drag.
  final List<String> choices;

  /// Up to three progressively stronger hints (SRS 15).
  final List<LocalizedText> hints;
  final LocalizedText explanation;

  /// Extra data the activity widget needs to render the interaction
  /// (digits to drag, sequence terms, expanded-form parts, etc.).
  final Map<String, dynamic> presentation;

  /// Optional language-dependent choice labels (e.g. number words). When
  /// set, presentation['choiceValues'] holds the canonical submitted value
  /// for each choice, index-aligned with this list.
  final List<LocalizedText>? localizedChoices;
}
