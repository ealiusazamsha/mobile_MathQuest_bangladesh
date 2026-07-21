import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Select the place-value pieces that add up to the target number.
class ExpandedFormActivity extends StatefulWidget {
  const ExpandedFormActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<ExpandedFormActivity> createState() => _ExpandedFormActivityState();
}

class _ExpandedFormActivityState extends State<ExpandedFormActivity> {
  final Set<int> _selectedIndexes = {};

  @override
  void didUpdateWidget(ExpandedFormActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _selectedIndexes.clear();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final tiles = (widget.question.presentation['tiles'] as List).cast<int>();
    final number = widget.question.presentation['number'].toString();
    String show(String v) => displayNumber(v,
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);

    final selectedSum = _selectedIndexes.fold<int>(0, (s, i) => s + tiles[i]);

    return Column(
      children: [
        const SizedBox(height: 24),
        Text(show(number), style: Theme.of(context).textTheme.displayMedium),
        Text('= ${show(selectedSum.toString())}',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < tiles.length; i++)
              FilterChip(
                selected: _selectedIndexes.contains(i),
                onSelected: (sel) => setState(() {
                  if (sel) {
                    _selectedIndexes.add(i);
                  } else {
                    _selectedIndexes.remove(i);
                  }
                }),
                label: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(show(tiles[i].toString()),
                      style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
          ],
        ),
        const Spacer(),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: _selectedIndexes.isNotEmpty,
          onPressed: () {
            final parts = _selectedIndexes.map((i) => tiles[i]).toList()
              ..sort();
            widget.onSubmit(parts.join('+'));
          },
        ),
      ],
    );
  }
}
