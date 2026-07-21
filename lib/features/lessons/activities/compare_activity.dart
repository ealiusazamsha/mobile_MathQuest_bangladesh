import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Choose <, > or = between two numbers.
class CompareActivity extends StatefulWidget {
  const CompareActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<CompareActivity> createState() => _CompareActivityState();
}

class _CompareActivityState extends State<CompareActivity> {
  String? _selected;

  @override
  void didUpdateWidget(CompareActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final a = widget.question.presentation['a'].toString();
    final b = widget.question.presentation['b'].toString();
    String show(String v) => displayNumber(v,
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);

    return Column(
      children: [
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _NumberCard(value: show(a)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  border: Border.all(width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(_selected ?? '',
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
            ),
            _NumberCard(value: show(b)),
          ],
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final sign in widget.question.choices)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FilterChip(
                  selected: _selected == sign,
                  onSelected: (_) => setState(() => _selected = sign),
                  label: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(sign,
                        style: Theme.of(context).textTheme.headlineMedium),
                  ),
                ),
              ),
          ],
        ),
        const Spacer(),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: _selected != null,
          onPressed: () => widget.onSubmit(_selected!),
        ),
      ],
    );
  }
}

class _NumberCard extends StatelessWidget {
  const _NumberCard({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(value, style: Theme.of(context).textTheme.headlineMedium),
        ),
      );
}
