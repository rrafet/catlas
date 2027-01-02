import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _zoneKey = 'selectedZone';
  static const _reportDraftKey = 'reportDraft';

  Future<String?> loadZone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_zoneKey);
  }

  Future<void> saveZone(String zone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_zoneKey, zone);
  }

  // The unfinished "What's wrong?" text of the Report a Cat form.
  Future<String?> loadReportDraft() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_reportDraftKey);
  }

  // An empty text removes the draft instead of saving it.
  Future<void> saveReportDraft(String text) async {
    final prefs = await SharedPreferences.getInstance();
    if (text.trim().isEmpty) {
      await prefs.remove(_reportDraftKey);
    } else {
      await prefs.setString(_reportDraftKey, text);
    }
  }

  Future<void> clearReportDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_reportDraftKey);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
