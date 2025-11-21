import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class PlatformUtils {
  // Check if running on web
  static bool get isWeb => kIsWeb;
  
  // Check if running on mobile (Android or iOS)
  static bool get isMobile {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }
  
  // Check if running on Android
  static bool get isAndroid {
    if (kIsWeb) return false;
    return Platform.isAndroid;
  }
  
  // Check if running on iOS
  static bool get isIOS {
    if (kIsWeb) return false;
    return Platform.isIOS;
  }
  
  // Check if running on desktop (macOS, Windows, Linux)
  static bool get isDesktop {
    if (kIsWeb) return false;
    return Platform.isMacOS || Platform.isWindows || Platform.isLinux;
  }
  
  // Get responsive breakpoints
  static bool isDesktopSize(BuildContext context) {
    return MediaQuery.of(context).size.width > 1024;
  }
  
  static bool isTabletSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > 768 && width <= 1024;
  }
  
  static bool isMobileSize(BuildContext context) {
    return MediaQuery.of(context).size.width <= 768;
  }
  
  // Get optimal padding based on platform and screen size
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isDesktopSize(context)) {
      return const EdgeInsets.symmetric(horizontal: 80, vertical: 40);
    } else if (isTabletSize(context)) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 24);
    } else {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    }
  }
  
  // Get optimal font size based on platform
  static double getResponsiveFontSize(BuildContext context, {
    required double desktop,
    required double tablet,
    required double mobile,
  }) {
    if (isDesktopSize(context)) return desktop;
    if (isTabletSize(context)) return tablet;
    return mobile;
  }
  
  // Get optimal touch target size (minimum 44x44 for mobile)
  static double getTouchTargetSize(BuildContext context) {
    if (isMobile && isMobileSize(context)) {
      return 44.0;
    }
    return 40.0;
  }
}



