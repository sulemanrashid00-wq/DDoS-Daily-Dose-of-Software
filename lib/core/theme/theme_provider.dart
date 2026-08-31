import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { obsidianDark, warmCyberSlate, frostLight }

/// Persisted theme engine: cycles Obsidian Dark -> Warm Cyber Slate ->
/// Frost Light and restores the last selection on startup.
class ThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'ddos_theme_mode';

  AppThemeMode _themeMode = AppThemeMode.obsidianDark;
  bool _isLoaded = false;

  AppThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  /// Restores the persisted selection. Safe to call before [runApp].
  Future<void> loadTheme() async {
    if (_isLoaded) return;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? stored = prefs.getString(_prefKey);
      if (stored != null) {
        _themeMode = AppThemeMode.values.firstWhere(
          (mode) => mode.name == stored,
          orElse: () => AppThemeMode.obsidianDark,
        );
      }
    } catch (_) {
      // Corrupt/missing storage: fall back to the default theme.
      _themeMode = AppThemeMode.obsidianDark;
    }
    _isLoaded = true;
    notifyListeners();
  }

  void setThemeMode(AppThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _persist();
    notifyListeners();
  }

  /// Cycles Obsidian Dark -> Warm Cyber Slate -> Frost Light -> Obsidian Dark.
  void cycleTheme() {
    switch (_themeMode) {
      case AppThemeMode.obsidianDark:
        _themeMode = AppThemeMode.warmCyberSlate;
      case AppThemeMode.warmCyberSlate:
        _themeMode = AppThemeMode.frostLight;
      case AppThemeMode.frostLight:
        _themeMode = AppThemeMode.obsidianDark;
    }
    _persist();
    notifyListeners();
  }

  /// Backwards-compatible alias used by existing call sites.
  void toggleTheme() => cycleTheme();

  bool get isLightMode => _themeMode == AppThemeMode.frostLight;

  Future<void> _persist() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, _themeMode.name);
    } catch (_) {
      // Persistence is best-effort; theme switching still works in-session.
    }
  }
}

