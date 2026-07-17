import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _keyOnboarding = 'has_seen_onboarding';
  static const String _keyServerUrl = 'server_url';
  static const String _keyDefaultLanguage = 'default_language';
  static const String _keyOcrEngine = 'ocr_engine';

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboarding) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarding, true);
  }

  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyServerUrl);
  }

  Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyServerUrl, url);
  }

  Future<String> getDefaultLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDefaultLanguage) ?? 'nepali';
  }

  Future<void> setDefaultLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDefaultLanguage, language);
  }

  Future<String> getOcrEngine() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyOcrEngine) ?? 'easyocr';
  }

  Future<void> setOcrEngine(String engine) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOcrEngine, engine);
  }
}
