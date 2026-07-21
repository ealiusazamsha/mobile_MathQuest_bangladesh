/// A short piece of learner-facing text in both supported languages.
class LocalizedText {
  const LocalizedText({required this.en, required this.bn});

  factory LocalizedText.fromMap(Map<String, dynamic> map) => LocalizedText(
        en: map['en'] as String? ?? '',
        bn: map['bn'] as String? ?? '',
      );

  final String en;
  final String bn;

  String forLanguage(String code) => code == 'bn' ? bn : en;

  Map<String, String> toMap() => {'en': en, 'bn': bn};
}
