import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/landing_screen.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CatlasApp());
}

class CatlasApp extends StatelessWidget {
  const CatlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catlas',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const LandingScreen(),
    );
  }
}
