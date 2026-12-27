import 'package:catlas/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a saved zone is loaded back', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsService();

    await settings.saveZone('A Dorms');

    expect(await settings.loadZone(), 'A Dorms');
  });

  test('loadZone returns null when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await SettingsService().loadZone(), isNull);
  });

  test('clear removes the saved zone', () async {
    SharedPreferences.setMockInitialValues({'selectedZone': 'A Dorms'});
    final settings = SettingsService();

    await settings.clear();

    expect(await settings.loadZone(), isNull);
  });
}
