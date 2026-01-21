import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen_dark.dart';
import 'theme/app_theme_dark.dart';

void main() async {
  // Add error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      print('Flutter Error: ${details.exception}');
      print('Stack: ${details.stack}');
    }
  };

  // Handle platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      print('Platform Error: $error');
      print('Stack: $stack');
    }
    return true;
  };

  // Initialize app with token loading
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService();
  await authService.loadFromStorage();

  runApp(
    ChangeNotifierProvider.value(
      value: authService,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Social Connect - Dark Edition',
        debugShowCheckedModeBanner: false,
        theme: AppThemeDark.theme, // Using the new dark theme
        themeMode: ThemeMode.dark, // Always dark mode
        home: Builder(
          builder: (context) {
            try {
              return const SplashScreenDark();
            } catch (e, stack) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $e', style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              );
            }
          },
        ),
    );
  }
}
