import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';

/// Adult gate (SRS 18, FR-016): multiply two two-digit numbers.
class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final ok = await showDialog<bool>(
        context: context, builder: (_) => const ParentGateDialog());
    return ok ?? false;
  }

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  late final int _a;
  late final int _b;
  final _controller = TextEditingController();
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _a = 11 + rng.nextInt(80);
    _b = 11 + rng.nextInt(80);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(loc.t('parent.title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(loc.t('parent.gatePrompt', {'a': '$_a', 'b': '$_b'})),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              errorText: _error ? loc.t('parent.gateWrong') : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(loc.t('common.cancel')),
        ),
        ElevatedButton(
          onPressed: () {
            if (int.tryParse(_controller.text.trim()) == _a * _b) {
              Navigator.of(context).pop(true);
            } else {
              setState(() => _error = true);
            }
          },
          child: Text(loc.t('common.confirm')),
        ),
      ],
    );
  }
}
