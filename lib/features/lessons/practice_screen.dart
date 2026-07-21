import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../domain/entities/generated_question.dart';
import 'activities/activity_router.dart';

/// One-off "practice a similar problem" screen (SRS 19.8). Generates a fresh
/// question from the same generator/difficulty; nothing is persisted, so a
/// student can retry safely.
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({
    super.key,
    required this.generatorId,
    required this.difficulty,
  });

  final String generatorId;
  final int difficulty;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  GeneratedQuestion? _question;
  bool? _correct;
  int _hintsShown = 0;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    final generator =
        ref.read(generatorRegistryProvider).byId(widget.generatorId);
    setState(() {
      _question = generator?.generate(
        difficulty: widget.difficulty,
        seed: Random().nextInt(0x7FFFFFFF),
      );
      _correct = null;
      _hintsShown = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final settings = ref.watch(appSettingsProvider);
    final question = _question;

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('review.practiceSimilar'))),
      body: SafeArea(
        child: question == null
            ? const Center(child: Icon(Icons.error_outline, size: 56))
            : _correct != null
                ? _feedback(loc, lang, question)
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(question.prompt.forLanguage(lang),
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center),
                      ),
                      for (var i = 0; i < _hintsShown; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: Card(
                            color:
                                Theme.of(context).colorScheme.tertiaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(question.hints[i].forLanguage(lang)),
                            ),
                          ),
                        ),
                      Expanded(
                        child: buildActivity(
                          question: question,
                          banglaDigits: settings.banglaDigits,
                          onSubmit: (answer) {
                            final ok = ref
                                .read(answerValidatorProvider)
                                .isCorrect(question, answer);
                            setState(() => _correct = ok);
                          },
                        ),
                      ),
                      if (_hintsShown < question.hints.length)
                        TextButton.icon(
                          onPressed: () => setState(() => _hintsShown++),
                          icon: const Icon(Icons.help_outline),
                          label: Text(loc.t('lesson.hint')),
                        ),
                    ],
                  ),
      ),
    );
  }

  Widget _feedback(
      AppLocalizations loc, String lang, GeneratedQuestion question) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          Icon(
            _correct! ? Icons.emoji_events : Icons.self_improvement,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(_correct! ? loc.t('lesson.correct') : loc.t('lesson.tryAgain'),
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(question.explanation.forLanguage(lang)),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _generate,
              child: Text(loc.t('results.replay')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(loc.t('common.back')),
            ),
          ),
        ],
      ),
    );
  }
}
