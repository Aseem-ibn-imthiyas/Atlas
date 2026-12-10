
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider =
NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  static const String _localeKey = 'atlas_locale';

  bool _userChangedLocale = false;

  @override
  Locale build() {
    _loadLocale();
    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    final preferences = await SharedPreferences.getInstance();

    if (!_userChangedLocale) {
      final languageCode = preferences.getString(_localeKey) ?? 'en';

      state = Locale(languageCode);
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' &&
        locale.languageCode != 'ta') {
      return;
    }

    _userChangedLocale = true;
    state = locale;

    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      _localeKey,
      locale.languageCode,
    );
  }
}
