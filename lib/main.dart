import 'core/services/environment.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/services/supabase_config.dart';
import 'repositories/projects_repository.dart';
import 'providers/settings_provider.dart';
import 'core/services/settings_storage.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/crash_reporting_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/projects_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await CrashReportingService.instance.initialize();

  final settingsStorage = await SettingsStorage.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(settingsStorage),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const CreativeOrganizerApp(),
    ),
  );
}

class CreativeOrganizerApp extends StatelessWidget {
  const CreativeOrganizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Environment.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();

        if (!Environment.isDev) return content;

        return Banner(
          message: 'DEV',
          location: BannerLocation.topEnd,
          color: Colors.deepOrange,
          child: content,
        );
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        return ChangeNotifierProvider(
          key: ValueKey(auth.user!.uid),
          create: (_) =>
              ProjectsProvider(repository: ProjectsRepository(auth.user!.uid)),
          child: Consumer<ProjectsProvider>(
            builder: (context, projects, child) {
              if (projects.isLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (projects.syncError != null) {
                return Scaffold(
                  body: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Помилка синхронізації: \${projects.syncError}',
                      ),
                    ),
                  ),
                );
              }

              return const HomeScreen();
            },
          ),
        );
      },
    );
  }
}
