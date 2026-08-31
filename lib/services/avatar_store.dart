import 'package:shared_preferences/shared_preferences.dart';

/// Persisted profile avatar (shared by the profile screen and the drawer).
class AvatarStore {
  static const String _prefKey = 'ddos_avatar_url';

  /// Neutral placeholder shown until the user picks an avatar.
  static const String fallbackAvatar =
      'https://api.dicebear.com/7.x/bottts/png?seed=DDoS';

  static Future<String> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefKey) ?? fallbackAvatar;
    } catch (_) {
      return fallbackAvatar;
    }
  }

  static Future<void> save(String url) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, url);
    } catch (_) {
      // Best-effort persistence.
    }
  }
}
