import 'package:flutter/material.dart';

import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';
import 'choice_activity.dart';
import 'clock_activity.dart';
import 'compare_activity.dart';
import 'expanded_form_activity.dart';
import 'fraction_activity.dart';
import 'numeric_entry_activity.dart';
import 'ordering_activity.dart';
import 'place_value_activity.dart';
import 'sequence_activity.dart';
import 'vertical_operation_activity.dart';

/// Maps a question type to its interactive activity widget (SRS 10.4).
/// Single source of truth used by both the lesson session and the
/// practice-similar screen.
///
/// Every branch carries a stable [Key] so tests and tooling can assert real
/// routing contracts. Unknown question types degrade to a working numeric
/// input under `activity-safe-fallback` (documented safe fallback) instead
/// of crashing.
Widget buildActivity({
  required GeneratedQuestion question,
  required bool banglaDigits,
  required AnswerCallback onSubmit,
}) {
  switch (question.questionType) {
    case 'drag_place_value':
      return PlaceValueActivity(
          key: const Key('activity-place-value'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'choose_comparison':
      return CompareActivity(
          key: const Key('activity-compare'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'build_expanded_form':
      return ExpandedFormActivity(
          key: const Key('activity-expanded-form'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'complete_sequence':
      return SequenceActivity(
          key: const Key('activity-sequence'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'order_numbers':
      return OrderingActivity(
          key: const Key('activity-ordering'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'choose_answer':
      return ChoiceActivity(
          key: const Key('activity-choice'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'fraction_model':
      return FractionActivity(
          key: const Key('activity-fraction'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'clock_face':
      return ClockActivity(
          key: const Key('activity-clock'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'vertical_operation':
      return VerticalOperationActivity(
          key: const Key('activity-vertical-operation'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    case 'numeric_entry':
      return NumericEntryActivity(
          key: const Key('activity-numeric-entry'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
    default:
      return NumericEntryActivity(
          key: const Key('activity-safe-fallback'),
          question: question,
          banglaDigits: banglaDigits,
          onSubmit: onSubmit);
  }
}
