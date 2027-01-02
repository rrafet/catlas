import 'package:catlas/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a saved report draft is loaded back', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsService();

    await settings.saveReportDraft('Limping near the library');

    expect(await settings.loadReportDraft(), 'Limping near the library');
  });

  test('loadReportDraft returns null when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await SettingsService().loadReportDraft(), isNull);
  });

  test('clearReportDraft removes the draft', () async {
    SharedPreferences.setMockInitialValues({'reportDraft': 'Limping'});
    final settings = SettingsService();

    await settings.clearReportDraft();

    expect(await settings.loadReportDraft(), isNull);
  });

  test('saving empty text removes the draft', () async {
    SharedPreferences.setMockInitialValues({'reportDraft': 'Limping'});
    final settings = SettingsService();

    await settings.saveReportDraft('   ');

    expect(await settings.loadReportDraft(), isNull);
  });
}
