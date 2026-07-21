import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Drag digits into a place-value chart to rebuild the number (SRS 7.2).
class PlaceValueActivity extends StatefulWidget {
  const PlaceValueActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<PlaceValueActivity> createState() => _PlaceValueActivityState();
}

class _PlaceValueActivityState extends State<PlaceValueActivity> {
  late List<String?> _slots; // left-to-right places
  late List<String> _pool; // draggable digit chips

  static const _placeLabelsEn = ['TTh', 'Th', 'H', 'T', 'O'];
  static const _placeLabelsBn = ['অযুত', 'হাজার', 'শতক', 'দশক', 'একক'];

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(PlaceValueActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _reset();
  }

  void _reset() {
    final count = widget.question.presentation['placeCount'] as int;
    _slots = List<String?>.filled(count, null);
    _pool = (widget.question.presentation['digits'] as List).cast<String>();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final count = _slots.length;
    final labels =
        (loc.isBangla ? _placeLabelsBn : _placeLabelsEn).sublist(5 - count);
    final complete = !_slots.contains(null);

    String show(String d) => displayNumber(d,
        isBangla: loc.isBangla, banglaDigits: widget.banglaDigits);

    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  Text(labels[i],
                      style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 4),
                  DragTarget<String>(
                    onAcceptWithDetails: (details) {
                      setState(() {
                        if (_slots[i] != null) _pool.add(_slots[i]!);
                        _slots[i] = details.data;
                        _pool.remove(details.data);
                      });
                    },
                    builder: (context, candidates, rejected) => GestureDetector(
                      onTap: _slots[i] == null
                          ? null
                          : () => setState(() {
                                _pool.add(_slots[i]!);
                                _slots[i] = null;
                              }),
                      child: Container(
                        width: 52,
                        height: 64,
                        decoration: BoxDecoration(
                          border: Border.all(
                            width: 2,
                            color: candidates.isNotEmpty
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: _slots[i] != null
                              ? Theme.of(context).colorScheme.primaryContainer
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _slots[i] == null ? '' : show(_slots[i]!),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final digit in _pool)
              Draggable<String>(
                data: digit,
                feedback: Material(
                  color: Colors.transparent,
                  child: _DigitChip(label: show(digit), dragging: true),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _DigitChip(label: show(digit)),
                ),
                child: _DigitChip(label: show(digit)),
              ),
          ],
        ),
        const Spacer(),
        CheckButton(
          label: loc.t('lesson.checkAnswer'),
          enabled: complete,
          onPressed: () => widget.onSubmit(_slots.join()),
        ),
      ],
    );
  }
}

class _DigitChip extends StatelessWidget {
  const _DigitChip({required this.label, this.dragging = false});

  final String label;
  final bool dragging;

  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: dragging
              ? [const BoxShadow(blurRadius: 8, color: Colors.black26)]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(label, style: Theme.of(context).textTheme.headlineSmall),
      );
}
