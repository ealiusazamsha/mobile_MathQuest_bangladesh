import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/bangla_digits.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Type the missing number of a sequence.
class SequenceActivity extends StatefulWidget {
  const SequenceActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<SequenceActivity> createState() => _SequenceActivityState();
}

class _SequenceActivityState extends State<SequenceActivity> {
  final _controller = TextEditingController();

  @override
  void didUpdateWidget(SequenceActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final terms = (widget.question.presentation['terms'] as List).cast<int>();
    final missingIndex = widget.question.presentation['missingIndex'] as int;
    String show(String v) => displayNumber(v,
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);

    return Column(
      children: [
        const SizedBox(height: 32),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < terms.length; i++)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: i == missingIndex
                      ? Theme.of(context).colorScheme.tertiaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  i == missingIndex ? '?' : show(terms[i].toString()),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
          ],
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9০-৯]')),
            ],
            decoration: const InputDecoration(border: OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const Spacer(),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: _controller.text.trim().isNotEmpty,
          onPressed: () => widget
              .onSubmit(BanglaDigits.toInternational(_controller.text.trim())),
        ),
      ],
    );
  }
}
