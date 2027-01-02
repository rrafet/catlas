import 'package:catlas/features/reports/report_cat_screen.dart';
import 'package:catlas/models/app_user.dart';
import 'package:catlas/providers/auth_provider.dart';
import 'package:catlas/providers/cat_provider.dart';
import 'package:catlas/providers/report_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes.dart';

void main() {
  late FakeReportService reportService;

  Future<void> pumpScreen(WidgetTester tester) async {
    reportService = FakeReportService();
    const user = AppUser(
      uid: 'user-1',
      email: 'alya@example.com',
      displayName: 'Alya',
      role: 'member',
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (context) =>
                AuthProvider(service: FakeAuthService(user: user)),
          ),
          ChangeNotifierProvider(
            create: (context) => CatProvider(
              service: FakeCatService(),
              sightingService: FakeSightingService(),
            ),
          ),
          ChangeNotifierProvider(
            create: (context) => ReportProvider(service: reportService),
          ),
        ],
        child: const MaterialApp(home: ReportCatScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sending an empty report shows the description error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await tester.tap(find.text('Send report'));
    await tester.pump();

    expect(find.text('Tell us a little about what you saw.'), findsOneWidget);
    expect(reportService.reports, isEmpty);
  });

  testWidgets('a saved draft is shown when the screen opens', (tester) async {
    SharedPreferences.setMockInitialValues({'reportDraft': 'Limping cat'});
    await pumpScreen(tester);

    expect(find.text('Limping cat'), findsOneWidget);
  });
}
