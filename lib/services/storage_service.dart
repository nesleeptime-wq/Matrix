import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Theme ──────────────────────────────────────────────────
  int get themeMode => _prefs.getInt(AppConstants.themeKey) ?? 0; // 0=system, 1=light, 2=dark
  Future<void> setThemeMode(int mode) => _prefs.setInt(AppConstants.themeKey, mode);

  // ── Onboarding ─────────────────────────────────────────────
  bool get onboardingDone => _prefs.getBool(AppConstants.onboardingKey) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(AppConstants.onboardingKey, true);

  // ── Homeserver ─────────────────────────────────────────────
  String get lastHomeserver => _prefs.getString('last_homeserver') ?? AppConstants.defaultHomeserver;
  Future<void> setLastHomeserver(String url) => _prefs.setString('last_homeserver', url);

  // ── Generic ────────────────────────────────────────────────
  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  bool? getBool(String key) => _prefs.getBool(key);
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  // ── Clear ──────────────────────────────────────────────────
  Future<void> clear() => _prefs.clear();
}
