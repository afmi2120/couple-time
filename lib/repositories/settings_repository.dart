import 'package:shared_preferences/shared_preferences.dart';

/// アプリ専用のキーだけを読み書きする。Web で他のデータを消さない。
class SettingsRepository {
  static const key = 'couple_time.v1';
  final _preferences = SharedPreferencesAsync();
  Future<String?> read() => _preferences.getString(key);
  Future<void> write(String? value) => value == null
      ? _preferences.remove(key)
      : _preferences.setString(key, value);
}
