import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

/// JSON-based localization (SRS 20.2). All learner-facing UI text lives in
/// assets/i18n/{bn,en}.json — never hard-coded in widgets.
class AppLocalizations {
  AppLocalizations(this.locale, this._strings);

  final Locale locale;
  final Map<String, String> _strings;

  static const supportedLocales = [Locale('bn'), Locale('en')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  /// Translates [key]; supports {placeholder} substitution via [args].
  String t(String key, [Map<String, String>? args]) {
    var value = _strings[key] ?? key;
    args?.forEach((k, v) {
      value = value.replaceAll('{$k}', v);
    });
    return value;
  }

  bool get isBangla => locale.languageCode == 'bn';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['bn', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final code = isSupported(locale) ? locale.languageCode : 'bn';
    final raw = await rootBundle.loadString('assets/i18n/$code.json');
    final map = (jsonDecode(raw) as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, v.toString()));
    return AppLocalizations(Locale(code), map);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
