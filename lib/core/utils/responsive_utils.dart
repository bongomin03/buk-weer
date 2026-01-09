import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Utility class to handle responsive design for web and mobile platforms
class ResponsiveUtils {
  /// Get appropriate design size based on platform
  static Size getDesignSize() {
    if (kIsWeb) {
      // For web, use a larger design size to prevent overflow
      return const Size(1440, 1024); // Desktop screen base size
    } else {
      // For mobile, use iPhone X as base
      return const Size(375, 812);
    }
  }

  /// Check if current platform is web
  static bool isWeb() => kIsWeb;

  /// Check if current platform is mobile
  static bool isMobile() => !kIsWeb;

  /// Get responsive value based on screen width
  static double getResponsiveWidth(BuildContext context, double mobileWidth) {
    if (kIsWeb) {
      final screenWidth = MediaQuery.of(context).size.width;
      // On web, constrain the width to prevent overly large elements
      if (screenWidth > 1200) {
        return mobileWidth * 2.5; // Scale up for large screens
      } else if (screenWidth > 800) {
        return mobileWidth * 2.0; // Scale moderately for tablets
      } else {
        return mobileWidth * 1.5; // Scale slightly for small screens
      }
    }
    return mobileWidth;
  }

  /// Get responsive value based on screen height
  static double getResponsiveHeight(BuildContext context, double mobileHeight) {
    if (kIsWeb) {
      final screenHeight = MediaQuery.of(context).size.height;
      if (screenHeight > 900) {
        return mobileHeight * 2.0;
      } else if (screenHeight > 600) {
        return mobileHeight * 1.5;
      }
    }
    return mobileHeight;
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, double mobileFontSize) {
    if (kIsWeb) {
      final screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth > 1200) {
        return mobileFontSize * 1.3;
      } else if (screenWidth > 800) {
        return mobileFontSize * 1.1;
      }
    }
    return mobileFontSize;
  }

  /// Get maximum content width for web
  static double getMaxContentWidth(BuildContext context) {
    if (kIsWeb) {
      final screenWidth = MediaQuery.of(context).size.width;
      // Constrain content to readable width on large screens
      if (screenWidth > 1200) {
        return 800;
      } else if (screenWidth > 800) {
        return 600;
      }
      return screenWidth * 0.9;
    }
    return MediaQuery.of(context).size.width;
  }
}
