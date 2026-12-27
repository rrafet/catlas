import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/main_shell.dart';
import 'features/auth/landing_screen.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/cat_provider.dart';
import 'providers/report_provider.dart';
import 'providers/station_provider.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: const CatlasApp(),
    ),
  );
}

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

class CatlasApp extends StatelessWidget {
  const CatlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;
    // New uid rebuilds the data providers; the navigator key keeps the route stack.
    return MultiProvider(
      key: ValueKey(uid),
      providers: [
        ChangeNotifierProvider(create: (context) => CatProvider()),
        ChangeNotifierProvider(create: (context) => ReportProvider()),
        ChangeNotifierProvider(create: (context) => StationProvider()),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Catlas',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isSignedIn ? const MainShell() : const LandingScreen();
  }
}
