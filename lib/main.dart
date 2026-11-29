import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'database/app_database.dart';
import 'providers/theme_provider.dart';
import 'providers/workout_provider.dart';
import 'repositories/workout_repository.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

  final database = AppDatabase();
  final repository = WorkoutRepository(database);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => WorkoutProvider(repository)),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(builder: (context, theme, _) => MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: FitTrackTheme.light(),
      darkTheme: FitTrackTheme.dark(),
      themeMode: theme.themeMode,
      routerConfig: router,
    ));
  }
}
