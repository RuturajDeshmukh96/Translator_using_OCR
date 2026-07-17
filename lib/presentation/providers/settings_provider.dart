import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/preferences/app_preferences.dart';

class SettingsState {
  final String defaultLanguage;

  const SettingsState({
    this.defaultLanguage = 'nepali',
  });

  SettingsState copyWith({
    String? defaultLanguage,
  }) {
    return SettingsState(
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final AppPreferences _prefs;

  SettingsNotifier(this._prefs) : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final language = await _prefs.getDefaultLanguage();

    state = SettingsState(
      defaultLanguage: language,
    );
  }


  Future<void> setDefaultLanguage(String language) async {
    await _prefs.setDefaultLanguage(language);
    state = state.copyWith(defaultLanguage: language);
  }

}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(AppPreferences());
});
