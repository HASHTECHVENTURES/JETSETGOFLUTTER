/// JETSET Flutter Application
/// 
/// This is the main entry point for the JETSET travel planning application.
/// The app provides features for trip planning, expense tracking, photo management,
/// and collaborative travel planning with AI-powered insights.
/// 
/// Architecture:
/// - State Management: Provider pattern (TripProvider, ExpenseProvider, PhotoProvider)
/// - Navigation: MaterialApp with named routes
/// - Platform Support: Web, Android, iOS
/// 
/// Author: JETSET Development Team
/// Version: 5.1.0

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'pages/home_page.dart';
import 'pages/dashboard_page.dart';
import 'providers/trip_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/photo_provider.dart';
import 'theme/app_theme.dart';
import 'utils/platform_utils.dart';

/// Main application entry point
/// 
/// Initializes the Flutter app with:
/// - Environment variable loading (.env file for API keys)
/// - Platform-specific orientation settings (portrait for mobile)
/// - System UI styling (transparent status bar)
Future<void> main() async {
  // Ensure Flutter bindings are initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file (for API keys, etc.)
  // If .env file doesn't exist, app continues without it (API features disabled)
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // .env file not found, continue without it
    debugPrint("Warning: .env file not found. API features may not work.");
  }

  // Lock mobile devices to portrait orientation for better UX
  if (PlatformUtils.isMobile) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // Configure system UI overlay (status bar and navigation bar)
  // Transparent bars with dark icons for modern look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Launch the application
  runApp(const JETSETApp());
}

/// Root application widget
/// 
/// Sets up:
/// - Provider state management (Trip, Expense, Photo providers)
/// - MaterialApp with theme and routing
/// - Platform-specific scroll behavior (web vs mobile)
class JETSETApp extends StatelessWidget {
  const JETSETApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // State management providers for app-wide data
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider()),      // Manages trips, itineraries
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),   // Manages expenses, budgets
        ChangeNotifierProvider(create: (_) => PhotoProvider()),     // Manages trip photos
      ],
      child: MaterialApp(
        title: 'JETSET - Travel Reimagined',
        debugShowCheckedModeBanner: false, // Hide debug banner in release
        theme: AppTheme.lightTheme, // Custom theme defined in app_theme.dart
        
        // Optimize scroll behavior for web (enable mouse/touch/stylus dragging)
        scrollBehavior: PlatformUtils.isWeb
            ? const MaterialScrollBehavior().copyWith(
                dragDevices: {
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.touch,
                  PointerDeviceKind.stylus,
                  PointerDeviceKind.unknown,
                },
              )
            : const MaterialScrollBehavior(),
        
        // Initial route: HomePage (onboarding/login screen)
        home: const HomePage(),
        
        // Named routes for navigation
        routes: {
          '/dashboard': (context) => const DashboardPage(),
        },
      ),
    );
  }
}
