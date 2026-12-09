
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeProvider =
NotifierProvider<ThemeNotifier, bool>(ThemeNotifier.new);

class ThemeNotifier extends Notifier<bool> {
  static const String _themeKey = 'atlas_dark_mode';

  bool _userChangedTheme = false;

  @override
  bool build() {
    _loadTheme();
    return false;
  }

  Future<void> _loadTheme() async {
    final preferences = await SharedPreferences.getInstance();

    if (!_userChangedTheme) {
      state = preferences.getBool(_themeKey) ?? false;
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    _userChangedTheme = true;
    state = isDark;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_themeKey, isDark);
  }
}
