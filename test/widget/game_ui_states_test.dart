import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/core/widgets/animated_number_counter.dart';
import 'package:mathquest_bangladesh/core/widgets/choice_button.dart';
import 'package:mathquest_bangladesh/core/widgets/feedback_panel.dart';
import 'package:mathquest_bangladesh/core/widgets/lesson_card.dart';
import 'package:mathquest_bangladesh/core/widgets/locked_chapter_overlay.dart';

void main() {
  testWidgets('LockedChapterOverlay exposes chapter-locked-state key',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LockedChapterOverlay(
            title: 'Locked',
            message: 'Complete prior chapter',
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('chapter-locked-state')), findsOneWidget);
  });

  testWidgets('LessonCard locked vs available', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              LessonCard(
                title: 'Open lesson',
                sequence: 1,
                stars: 2,
                state: LessonCardState.available,
                onTap: () {},
              ),
              LessonCard(
                title: 'Locked lesson',
                sequence: 2,
                stars: 0,
                state: LessonCardState.locked,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('lesson-card-1')), findsOneWidget);
    expect(find.byKey(const Key('lesson-card-2')), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('ChoiceButton selection state is tappable', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChoiceButton(
            key: const Key('choice-a'),
            label: '42',
            state: ChoiceButtonState.selected,
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('choice-a')));
    expect(taps, 1);
  });

  testWidgets('FeedbackPanel success and retry titles', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FeedbackPanel(
                success: true,
                title: 'Well done!',
                message: 'Nice work',
              ),
              FeedbackPanel(
                success: false,
                title: 'Try again',
                message: 'Have another go',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Well done!'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
  });

  testWidgets('AnimatedNumberCounter skips tween when animations disabled',
      (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: AnimatedNumberCounter(value: 42),
          ),
        ),
      ),
    );
    expect(find.text('42'), findsOneWidget);
  });
}
