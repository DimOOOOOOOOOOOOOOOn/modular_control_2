// ============================================================
// ЗАВДАННЯ 1 — Локальне збереження даних (SharedPreferences)
// ============================================================
// Пакет: shared_preferences: ^2.2.2
//
// Клас зберігає:
//   - тему (dark/light)         → bool
//   - мову ('uk'/'en')          → String
//   - дату останнього входу     → DateTime як ISO 8601

import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  // ── Ключі ────────────────────────────────────────────────
  static const String _keyTheme = 'isDark';
  static const String _keyLanguage = 'language';
  static const String _keyLastLogin = 'lastLogin';

  // ── Тема ─────────────────────────────────────────────────

  /// Зберігає вибір теми: true = темна, false = світла
  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, isDark);
  }

  /// Повертає збережену тему. За замовчуванням: false (світла)
  Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTheme) ?? false;
  }

  // ── Мова ─────────────────────────────────────────────────

  /// Зберігає код мови: 'uk' або 'en'
  Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  /// Повертає збережену мову. За замовчуванням: 'uk'
  Future<String> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'uk';
  }

  // ── Дата останнього входу ────────────────────────────────

  /// Зберігає дату як рядок ISO 8601
  /// Приклад: '2024-05-15T14:30:00.000'
  Future<void> saveLastLogin(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastLogin, date.toIso8601String());
  }

  /// Повертає дату останнього входу або null якщо ще не було входу
  Future<DateTime?> loadLastLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastLogin);
    if (raw == null) return null; // ще не було входу
    try {
      return DateTime.parse(raw); // парсимо ISO 8601 → DateTime
    } catch (_) {
      return null; // рядок пошкоджений
    }
  }

  // ── Очищення ─────────────────────────────────────────────

  /// Видаляє всі налаштування
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyTheme);
    await prefs.remove(_keyLanguage);
    await prefs.remove(_keyLastLogin);
  }
}
