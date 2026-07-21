import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/providers.dart';
import '../../domain/entities/question_attempt.dart';

/// Review past mistakes with the regenerated question + explanation
/// (SRS 19.8, FR-018). Questions are reproduced from their stored seed.
class MistakeReviewScreen extends ConsumerStatefulWidget {
  const MistakeReviewScreen({super.key});

  @override
  ConsumerState<MistakeReviewScreen> createState() =>
      _MistakeReviewScreenState();
}

class _MistakeReviewScreenState extends ConsumerState<MistakeReviewScreen> {
  late Future<List<QuestionAttempt>> _future;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(activeProfileProvider);
    _future = profile == null
        ? Future.value(const [])
        : ref.read(progressRepositoryProvider).getMistakes(profile.id, 20);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc.t('results.reviewMistakes'))),
      body: FutureBuilder<List<QuestionAttempt>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const <QuestionAttempt>[];
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events, size: 64),
                  const SizedBox(height: 12),
                  Text(loc.t('lesson.correct')),
                ],
              ),
            );
          }
          final registry = ref.read(generatorRegistryProvider);
          final lang = loc.locale.languageCode;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final attempt = items[i];
              final generator = registry.byId(attempt.generatorId);
              final question = generator?.generate(
                  difficulty: attempt.difficulty, seed: attempt.questionSeed);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (question != null)
                        Text(question.prompt.forLanguage(lang),
                            style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('${loc.t('review.yourAnswer')}: '
                          '${attempt.submittedAnswer}'),
                      Text('${loc.t('review.correctAnswer')}: '
                          '${attempt.correctAnswer}'),
                      if (question != null) ...[
                        const SizedBox(height: 8),
                        Text('${loc.t('review.explanation')}: '
                            '${question.explanation.forLanguage(lang)}'),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.replay),
                            label: Text(loc.t('review.practiceSimilar')),
                            onPressed: () => context.push(
                              '/practice',
                              extra: (
                                attempt.generatorId,
                                attempt.difficulty,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
