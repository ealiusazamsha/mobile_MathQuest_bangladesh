import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathquest_bangladesh/domain/stories/story_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 14 chapters have EN and BN stories with required triggers',
      () async {
    const triggers = {
      'chapter_opened',
      'lesson_opened',
      'guardian_opened',
      'chapter_completed',
    };
    final ids = <String>{};
    for (final lang in ['en', 'bn']) {
      for (var ch = 1; ch <= 14; ch++) {
        final story = await StoryCatalog.load(ch, lang);
        expect(story.chapterId, ch);
        expect(story.segments.length, greaterThanOrEqualTo(4));
        final found = story.segments.map((s) => s.trigger).toSet();
        expect(found.containsAll(triggers), isTrue,
            reason: 'missing triggers in $lang ch$ch');
        for (final seg in story.segments) {
          expect(seg.text.trim().isNotEmpty, isTrue);
          expect(seg.captionRequired, isTrue);
          expect(ids.add('${lang}_${seg.id}'), isTrue,
              reason: 'duplicate segment ${seg.id}');
          if (seg.audioAsset.isNotEmpty) {
            final key = seg.audioAsset.startsWith('assets/')
                ? seg.audioAsset
                : 'assets/${seg.audioAsset}';
            // Asset presence is validated via rootBundle load attempt.
            try {
              await rootBundle.load(key);
            } catch (_) {
              // audio/voice paths omit assets/ prefix in JSON for AssetSource
              final alt = seg.audioAsset.startsWith('audio/')
                  ? 'assets/${seg.audioAsset}'
                  : seg.audioAsset;
              await rootBundle.load(alt);
            }
          }
        }
      }
    }
  });

  test('guide character names are set', () {
    expect(GuideCharacter.englishName, 'Nodi');
    expect(GuideCharacter.banglaName, 'নদী');
  });
}
