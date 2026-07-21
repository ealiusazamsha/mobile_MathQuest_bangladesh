import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Reorder number cards: tap cards to add them to the answer row in order;
/// tap an answer card to send it back (SRS 11.1: ordering numbers).
class OrderingActivity extends StatefulWidget {
  const OrderingActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<OrderingActivity> createState() => _OrderingActivityState();
}

class _OrderingActivityState extends State<OrderingActivity> {
  late List<int> _pool;
  final List<int> _ordered = [];

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(OrderingActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _reset();
  }

  void _reset() {
    _pool = (widget.question.presentation['numbers'] as List).cast<int>();
    _ordered.clear();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    String show(int v) => displayNumber(v.toString(),
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);

    return Column(
      children: [
        const SizedBox(height: 16),
        // Answer row.
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minHeight: 76),
          decoration: BoxDecoration(
            border: Border.all(
                color: Theme.of(context).colorScheme.outline, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in _ordered)
                ActionChip(
                  label: Text(show(n)),
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  onPressed: () => setState(() {
                    _ordered.remove(n);
                    _pool.add(n);
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final n in _pool)
              ActionChip(
                label: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(show(n),
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                onPressed: () => setState(() {
                  _pool.remove(n);
                  _ordered.add(n);
                }),
              ),
          ],
        ),
        const Spacer(),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: _pool.isEmpty,
          onPressed: () => widget.onSubmit(_ordered.join(',')),
        ),
      ],
    );
  }
}
