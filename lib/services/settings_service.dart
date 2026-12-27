import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _zoneKey = 'selectedZone';

  Future<String?> loadZone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_zoneKey);
  }

  Future<void> saveZone(String zone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_zoneKey, zone);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
