import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/auth_service.dart';
import 'screens/calculator_screen.dart';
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
  
  // Load .env file if it exists (optional, won't throw error if file doesn't exist)
  try {
    await dotenv.load(fileName: ".env");
    if (kDebugMode) {
      print(
          'Loaded .env file. BASE_URL: ${dotenv.env['BASE_URL'] ?? 'not set'}');
    }
  } catch (e) {
    if (kDebugMode) {
      print('.env file not found or error loading it: $e');
      print('Using default baseUrl values');
    }
  }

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
      title: 'الآلة الحاسبة',
        debugShowCheckedModeBanner: false,
        theme: AppThemeDark.theme, // Using the new dark theme
        themeMode: ThemeMode.dark, // Always dark mode
        home: Builder(
          builder: (context) {
            try {
              return const CalculatorScreen();
            } catch (e) {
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
