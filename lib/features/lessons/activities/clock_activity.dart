import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../core/utilities/number_display.dart';
import '../../../domain/entities/generated_question.dart';
import 'activity_common.dart';

/// Analog clock face plus multiple-choice time answers.
///
/// Expects presentation keys: `hour` (1–12), `minute` (0–59), and
/// `choiceValues` (canonical submit strings such as `"3:30"`).
class ClockActivity extends StatefulWidget {
  const ClockActivity({
    super.key,
    required this.question,
    required this.banglaDigits,
    required this.onSubmit,
  });

  final GeneratedQuestion question;
  final bool banglaDigits;
  final AnswerCallback onSubmit;

  @override
  State<ClockActivity> createState() => _ClockActivityState();
}

class _ClockActivityState extends State<ClockActivity> {
  int? _selected;

  @override
  void didUpdateWidget(ClockActivity old) {
    super.didUpdateWidget(old);
    if (old.question.seed != widget.question.seed) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final q = widget.question;
    final hour = q.presentation['hour'] as int;
    final minute = q.presentation['minute'] as int;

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

    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: CustomPaint(
            painter: _ClockPainter(
              hour: hour,
              minute: minute,
              faceColor: scheme.surfaceContainerHighest,
              rimColor: scheme.outline,
              handColor: scheme.primary,
              tickColor: scheme.onSurface,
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
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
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

class _ClockPainter extends CustomPainter {
  _ClockPainter({
    required this.hour,
    required this.minute,
    required this.faceColor,
    required this.rimColor,
    required this.handColor,
    required this.tickColor,
  });

  final int hour;
  final int minute;
  final Color faceColor;
  final Color rimColor;
  final Color handColor;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;

    final face = Paint()..color = faceColor;
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = rimColor;
    canvas.drawCircle(center, radius, face);
    canvas.drawCircle(center, radius, rim);

    final tick = Paint()
      ..strokeWidth = 2
      ..color = tickColor
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 - math.pi / 2;
      final outer = Offset(
        center.dx + math.cos(angle) * (radius - 4),
        center.dy + math.sin(angle) * (radius - 4),
      );
      final inner = Offset(
        center.dx + math.cos(angle) * (radius - 14),
        center.dy + math.sin(angle) * (radius - 14),
      );
      canvas.drawLine(inner, outer, tick);
    }

    final h = hour % 12;
    final minuteAngle = minute * math.pi / 30 - math.pi / 2;
    final hourAngle = (h * 30 + minute * 0.5) * math.pi / 180 - math.pi / 2;

    final hand = Paint()
      ..color = handColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(hourAngle) * radius * 0.5,
        center.dy + math.sin(hourAngle) * radius * 0.5,
      ),
      hand,
    );
    hand.strokeWidth = 3;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(minuteAngle) * radius * 0.72,
        center.dy + math.sin(minuteAngle) * radius * 0.72,
      ),
      hand,
    );
    canvas.drawCircle(center, 5, Paint()..color = handColor);
  }

  @override
  bool shouldRepaint(covariant _ClockPainter old) =>
      old.hour != hour ||
      old.minute != minute ||
      old.faceColor != faceColor ||
      old.rimColor != rimColor ||
      old.handColor != handColor ||
      old.tickColor != tickColor;
}
