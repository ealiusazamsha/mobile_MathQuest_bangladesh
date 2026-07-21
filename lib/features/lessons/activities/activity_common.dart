import 'package:flutter/material.dart';

typedef AnswerCallback = void Function(String answer);

/// Shared "check answer" button used by all activities.
class CheckButton extends StatelessWidget {
  const CheckButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: enabled ? onPressed : null,
            child: Text(label),
          ),
        ),
      );
}
