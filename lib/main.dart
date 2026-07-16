import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_scaffold.dart';
import 'providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (Requires google-services.json for Android, GoogleService-Info.plist for iOS)
  // For the demonstration, we'll initialize without options, assuming they are bundled, 
  // or catch the error if they are not to avoid a hard crash during UI dev.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  // Ensure SharedPreferences is loaded before starting the app to make settings synchronous on boot
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(AsyncValue.data(prefs)),
      ],
      child: const EnergyMonitorApp(),
    ),
  );
}

class EnergyMonitorApp extends ConsumerWidget {
  const EnergyMonitorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Giám Sát Năng Lượng',
      debugShowCheckedModeBanner: false,
      themeMode: settings['darkMode'] ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const MainScaffold();
          }
          return const LoginScreen();
        },
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Lỗi: $e'))),
      ),
    );
  }
}
