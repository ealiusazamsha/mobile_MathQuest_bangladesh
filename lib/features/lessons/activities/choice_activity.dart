import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../core/widgets/choice_button.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Single-select multiple choice. Supports language-dependent choice labels
/// via [GeneratedQuestion.localizedChoices]; the submitted answer is always
/// the canonical value from presentation['choiceValues'].
class ChoiceActivity extends StatefulWidget {
  const ChoiceActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<ChoiceActivity> createState() => _ChoiceActivityState();
}

class _ChoiceActivityState extends State<ChoiceActivity> {
  int? _selected;

  @override
  void didUpdateWidget(ChoiceActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final q = widget.question;
    final values = (q.presentation['choiceValues'] as List?)
            ?.map((v) => v.toString())
            .toList() ??
        q.choices;
    final labels = q.localizedChoices != null
        ? q.localizedChoices!.map((c) => c.forLanguage(lang)).toList()
        : values
            .map((v) => displayNumber(v,
                isBangla: loc.isBangla, banglaDigits: widget.banglaDigits))
            .toList();

    return Column(
      children: [
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: labels.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ChoiceButton(
                label: labels[i],
                state: _selected == i
                    ? ChoiceButtonState.selected
                    : ChoiceButtonState.neutral,
                onPressed: () => setState(() => _selected = i),
              ),
            ),
          ),
        ),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: _selected != null,
          onPressed: () => widget.onSubmit(values[_selected!]),
        ),
      ],
    );
  }
}
