import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Visual fraction model (bar or circle) plus multiple-choice answers.
///
/// Expects presentation keys: `numerator`, `denominator`, `shaded`, `shape`
/// (`bar` | `circle`), and `choiceValues` (canonical submit values).
class FractionActivity extends StatefulWidget {
  const FractionActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<FractionActivity> createState() => _FractionActivityState();
}

class _FractionActivityState extends State<FractionActivity> {
  int? _selected;

  @override
  void didUpdateWidget(FractionActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final q = widget.question;
    final denominator = q.presentation['denominator'] as int;
    final shaded = (q.presentation['shaded'] as int?) ??
        (q.presentation['numerator'] as int? ?? 0);
    final shape = (q.presentation['shape'] as String?) ?? 'bar';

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

    final fill = Theme.of(context).colorScheme.primary;
    final empty = Theme.of(context).colorScheme.surfaceContainerHighest;
    final border = Theme.of(context).colorScheme.outline;

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: CustomPaint(
            painter: _FractionPainter(
              denominator: denominator,
              shaded: shaded,
              shape: shape,
              fillColor: fill,
              emptyColor: empty,
              borderColor: border,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: labels.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Material(
                color: _selected == i
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _selected = i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    alignment: Alignment.centerLeft,
                    child: Text(labels[i],
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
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

class _FractionPainter extends CustomPainter {
  _FractionPainter({
    required this.denominator,
    required this.shaded,
    required this.shape,
    required this.fillColor,
    required this.emptyColor,
    required this.borderColor,
  });

  final int denominator;
  final int shaded;
  final String shape;
  final Color fillColor;
  final Color emptyColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (denominator <= 0) return;
    if (shape == 'circle') {
      _paintCircle(canvas, size);
    } else {
      _paintBar(canvas, size);
    }
  }

  void _paintBar(Canvas canvas, Size size) {
    final pad = 16.0;
    final rect = Rect.fromLTWH(
      pad,
      size.height * 0.28,
      size.width - pad * 2,
      size.height * 0.44,
    );
    final sliceW = rect.width / denominator;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = borderColor;

    for (var i = 0; i < denominator; i++) {
      final r = Rect.fromLTWH(
        rect.left + i * sliceW,
        rect.top,
        sliceW,
        rect.height,
      );
      fill.color = i < shaded ? fillColor : emptyColor;
      canvas.drawRect(r, fill);
      canvas.drawRect(r, stroke);
    }
  }

  void _paintCircle(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height) - 24;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = side / 2;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = borderColor;

    final sweep = 2 * math.pi / denominator;
    // Start at top (−π/2).
    var start = -math.pi / 2;
    for (var i = 0; i < denominator; i++) {
      fill.color = i < shaded ? fillColor : emptyColor;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        fill,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        stroke,
      );
      start += sweep;
    }
    canvas.drawCircle(center, radius, stroke);
  }

  @override
  bool shouldRepaint(covariant _FractionPainter old) =>
      old.denominator != denominator ||
      old.shaded != shaded ||
      old.shape != shape ||
      old.fillColor != fillColor ||
      old.emptyColor != emptyColor ||
      old.borderColor != borderColor;
}
