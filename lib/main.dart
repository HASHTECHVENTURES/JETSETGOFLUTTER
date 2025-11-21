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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // .env file not found, continue without it
    debugPrint("Warning: .env file not found. API features may not work.");
  }
  
  // Set preferred orientations for mobile
  if (PlatformUtils.isMobile) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  runApp(const JETSETApp());
}

class JETSETApp extends StatelessWidget {
  const JETSETApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => PhotoProvider()),
      ],
      child: MaterialApp(
        title: 'JETSET - Travel Reimagined',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Enable scroll physics optimization for web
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
        home: const HomePage(),
        routes: {
          '/dashboard': (context) => const DashboardPage(),
        },
      ),
    );
  }
}
