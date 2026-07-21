import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/entities/generated_question.dart';
import 'package:mathquest_bangladesh/domain/entities/localized_text.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter2_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter3_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/chapter4_generators.dart';
import 'package:mathquest_bangladesh/domain/generators/generator_registry_factory.dart';
import 'package:mathquest_bangladesh/domain/generators/place_value_generator.dart';
import 'package:mathquest_bangladesh/features/lessons/activities/activity_router.dart';
import 'package:mathquest_bangladesh/features/lessons/activities/choice_activity.dart';
import 'package:mathquest_bangladesh/features/lessons/activities/numeric_entry_activity.dart';
import 'package:mathquest_bangladesh/features/lessons/activities/place_value_activity.dart';
import 'package:mathquest_bangladesh/features/lessons/activities/vertical_operation_activity.dart';

import 'helpers/widget_harness.dart';

/// Shared-infrastructure regression: every question type must route to a
/// real interactive activity (never a placeholder), including the new
/// vertical_operation route, with Chapter 1 routing unchanged.
/// Uses the synchronous-localization harness (see widget_harness.dart for
/// the root cause of the earlier async-bootstrap failures).
void main() {
  Future<void> pumpActivity(
      WidgetTester tester, GeneratedQuestion question) async {
    await tester.pumpWidget(harnessApp(buildActivity(
      question: question,
      banglaDigits: false,
      onSubmit: (_) {},
    )));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('chapter 1 place-value still routes to its drag activity',
      (tester) async {
    const g = PlaceValueGenerator();
    await pumpActivity(tester, g.generate(difficulty: 2, seed: 11));
    await pumpUntilFound(tester, find.byKey(const Key('activity-place-value')));
    expect(find.byType(PlaceValueActivity), findsOneWidget);
    expect(find.byType(Draggable<String>), findsWidgets,
        reason: 'must be interactive, not a static display');
  });

  testWidgets(
      'vertical_operation routes to the column activity and is '
      'interactive', (tester) async {
    const g = AddCarryingGenerator();
    final q = g.generate(difficulty: 1, seed: 3);
    await pumpActivity(tester, q);
    await pumpUntilFound(
        tester, find.byKey(const Key('activity-vertical-operation')));
    expect(find.byType(VerticalOperationActivity), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    // Check button disabled until input exists (submit-guard baseline).
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '123');
    await tester.pump();
    final enabled = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(enabled.onPressed, isNotNull);
  });

  testWidgets('numeric entry with array metadata renders the dot model',
      (tester) async {
    const g = ArraysGenerator();
    final q = g.generate(difficulty: 1, seed: 5);
    await pumpActivity(tester, q);
    await pumpUntilFound(
        tester, find.byKey(const Key('activity-numeric-entry')));
    expect(find.byType(NumericEntryActivity), findsOneWidget);
    final rows = q.presentation['arrayRows'] as int;
    final cols = q.presentation['arrayCols'] as int;
    expect(find.bySemanticsLabel('$rows x $cols'), findsOneWidget,
        reason: 'array dot model must render');
  });

  testWidgets('quotient/remainder routes to choice with bilingual labels',
      (tester) async {
    const g = DivRemainderGenerator();
    final q = g.generate(difficulty: 2, seed: 9);
    await pumpActivity(tester, q);
    await pumpUntilFound(tester, find.byKey(const Key('activity-choice')));
    expect(find.byType(ChoiceActivity), findsOneWidget);
    expect(find.textContaining('Quotient'), findsWidgets);
  });

  testWidgets('guardians route per delegated question type', (tester) async {
    const guardian = Chapter2GuardianGenerator();
    // Seed 0 -> ADD.VERTICAL -> vertical_operation.
    await pumpActivity(tester, guardian.generate(difficulty: 1, seed: 0));
    await pumpUntilFound(
        tester, find.byKey(const Key('activity-vertical-operation')));
    expect(find.byType(VerticalOperationActivity), findsOneWidget);
    // Seed 4 -> AS.WORD_PROBLEMS -> numeric entry.
    await pumpActivity(tester, guardian.generate(difficulty: 1, seed: 4));
    await pumpUntilFound(
        tester, find.byKey(const Key('activity-numeric-entry')));
    expect(find.byType(NumericEntryActivity), findsOneWidget);
  });

  testWidgets('unknown question types fail safe to a working numeric input',
      (tester) async {
    const q = GeneratedQuestion(
      generatorId: 'X.TEST',
      skillId: 'X.TEST',
      questionType: 'never_heard_of_it',
      difficulty: 1,
      seed: 1,
      prompt: LocalizedText(en: 'test', bn: 'test'),
      correctAnswer: '1',
      choices: [],
      hints: [],
      explanation: LocalizedText(en: 'e', bn: 'e'),
      presentation: {},
    );
    await pumpActivity(tester, q);
    await pumpUntilFound(
        tester, find.byKey(const Key('activity-safe-fallback')));
    expect(find.byType(NumericEntryActivity), findsOneWidget,
        reason: 'unknown types must degrade to a working input, not crash');
    expect(find.byType(TextField), findsOneWidget);
  });

  test('every registered generator maps to a known activity type', () {
    const knownTypes = {
      'drag_place_value',
      'choose_comparison',
      'build_expanded_form',
      'complete_sequence',
      'order_numbers',
      'choose_answer',
      'fraction_model',
      'clock_face',
      'vertical_operation',
      'numeric_entry',
      'mixed', // guardians delegate before rendering
    };
    final registry = buildGeneratorRegistry();
    for (final id in registry.ids) {
      final generator = registry.byId(id)!;
      expect(knownTypes, contains(generator.questionType),
          reason: '$id declares unknown type ${generator.questionType}');
      // Guardians must never emit 'mixed' from generate().
      final q = generator.generate(difficulty: 1, seed: 12);
      expect(q.questionType, isNot('mixed'),
          reason: '$id emitted an unrenderable mixed question');
    }
  });
}
