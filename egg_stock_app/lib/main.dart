import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config/firebase_config.dart';
import 'utils/theme.dart';
import 'utils/constants.dart';
import 'screens/splash/splash_screen.dart';

/// Main entry point for the EGG Stock application
///
/// This app provides Korean stock market RS (Relative Strength) screening
/// based on William O'Neil's methodology.
void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await FirebaseConfig.initialize();
  } catch (e) {
    debugPrint('Failed to initialize Firebase: $e');
    // Continue anyway - error will be shown in UI
  }

  // Initialize Google Mobile Ads
  await MobileAds.instance.initialize();

  // Run the app with Riverpod
  runApp(
    const ProviderScope(
      child: EggStockApp(),
    ),
  );
}

/// Root application widget
class EggStockApp extends StatelessWidget {
  const EggStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // App Configuration
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme Configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Follow system theme

      // Splash Screen (shows ad then navigates to HomeScreen)
      home: const SplashScreen(),

      // App-wide configuration
      builder: (context, child) {
        // Configure text scaling and other global settings
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0), // Prevent text scaling
          ),
          child: child!,
        );
      },
    );
  }
}
