import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/bangla_digits.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Free numeric entry, optionally showing a highlighted reference number
/// (used for predecessor/successor and generic numeric questions).
class NumericEntryActivity extends StatefulWidget {
  const NumericEntryActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<NumericEntryActivity> createState() => _NumericEntryActivityState();
}

class _NumericEntryActivityState extends State<NumericEntryActivity> {
  final _controller = TextEditingController();

  @override
  void didUpdateWidget(NumericEntryActivity old) {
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
    final reference = widget.question.presentation['reference']?.toString();
    final direction = widget.question.presentation['direction'] as String?;

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(minHeight: MediaQuery.of(context).size.height * 0.4),
        child: Column(
          children: [
            const SizedBox(height: 24),
            if (reference != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (direction == 'before')
                    const Icon(Icons.arrow_back, size: 32),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        displayNumber(reference,
                            isBangla: loc.isBangla,
                            banglaDigits: widget.banglaDigits),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                  ),
                  if (direction == 'after')
                    const Icon(Icons.arrow_forward, size: 32),
                ],
              ),
            if (widget.question.presentation['arrayRows'] != null)
              _DotArray(
                rows: widget.question.presentation['arrayRows'] as int,
                cols: widget.question.presentation['arrayCols'] as int,
              ),
            const SizedBox(height: 24),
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
            const SizedBox(height: 24),
            CheckButton(
              label: loc.t('lesson.checkAnswer'),
              enabled: _controller.text.trim().isNotEmpty,
              onPressed: () => widget.onSubmit(
                  BanglaDigits.toInternational(_controller.text.trim())),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple dot array used by MUL.ARRAYS (rows × columns visual model).
class _DotArray extends StatelessWidget {
  const _DotArray({required this.rows, required this.cols});

  final int rows;
  final int cols;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: '$rows x $cols',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < rows; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < cols; c++)
                  Padding(
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
