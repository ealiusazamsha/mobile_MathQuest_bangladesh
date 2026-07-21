import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/bangla_digits.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Column-arithmetic activity: renders the operands stacked vertically with
/// the operator, and takes a numeric answer. Used by addition, subtraction,
/// multi-digit multiplication and long division (SRS 11.2-11.4).
class VerticalOperationActivity extends StatefulWidget {
  const VerticalOperationActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<VerticalOperationActivity> createState() =>
      _VerticalOperationActivityState();
}

class _VerticalOperationActivityState extends State<VerticalOperationActivity> {
  final _controller = TextEditingController();

  @override
  void didUpdateWidget(VerticalOperationActivity old) {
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
    final operands =
        (widget.question.presentation['operands'] as List).cast<int>();
    final operator = widget.question.presentation['operator'] as String;
    String show(Object v) => displayNumber(v.toString(),
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);
    final digitStyle = Theme.of(context)
        .textTheme
        .displaySmall
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(show(operands[0]), style: digitStyle),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(operator,
                          style: digitStyle,
                          semanticsLabel: _operatorLabel(loc, operator)),
                      const SizedBox(width: 12),
                      Text(show(operands[1]), style: digitStyle),
                    ],
                  ),
                  const Divider(thickness: 2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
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
          const SizedBox(height: 16),
          CheckButton(
            label: loc.t('lesson.checkAnswer'),
            enabled: _controller.text.trim().isNotEmpty,
            onPressed: () => widget.onSubmit(
                BanglaDigits.toInternational(_controller.text.trim())),
          ),
        ],
      ),
    );
  }

  String _operatorLabel(AppLocalizations loc, String operator) =>
      switch (operator) {
        '+' => loc.isBangla ? 'যোগ' : 'plus',
        '-' || '−' => loc.isBangla ? 'বিয়োগ' : 'minus',
        '×' => loc.isBangla ? 'গুণ' : 'times',
        _ => loc.isBangla ? 'ভাগ' : 'divided by',
      };
}
