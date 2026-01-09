import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Utility class for responsive sizing
class Responsive {
  /// Returns a font size that's properly scaled but clamped to prevent
  /// excessive sizing on very small or very large screens
  static double fontSize(double size) {
    final scaled = size.sp;
    // Get screen width
    final screenWidth = 1.sw;

    // For web, use more conservative scaling
    if (kIsWeb) {
      // Constrain font sizes on web to prevent them from being too large
      return size.clamp(10.0, 32.0);
    }

    // For very small screens (< 320px), reduce font size
    if (screenWidth < 320) {
      return scaled * 0.85;
    }
    // For small screens (320-360px), slightly reduce
    else if (screenWidth < 360) {
      return scaled * 0.9;
    }
    // For normal screens, use standard scaling
    else if (screenWidth < 400) {
      return scaled * 0.95;
    }
    // For larger screens, use full scaling
    return scaled;
  }

  /// Returns horizontal spacing that's responsive
  static double width(double width) {
    final scaled = width.w;
    final screenWidth = 1.sw;

    // For web, use fixed values to prevent scaling issues
    if (kIsWeb) {
      return width.clamp(4.0, 48.0);
    }

    // Reduce spacing on very small screens
    if (screenWidth < 320) {
      return scaled * 0.8;
    } else if (screenWidth < 360) {
      return scaled * 0.9;
    }
    return scaled;
  }

  /// Returns vertical spacing that's responsive
  static double height(double height) {
    final scaled = height.h;
    final screenHeight = 1.sh;

    // For web, use fixed values to prevent scaling issues
    if (kIsWeb) {
      return height.clamp(4.0, 80.0);
    }

    // Reduce spacing on very small screens
    if (screenHeight < 640) {
      return scaled * 0.8;
    } else if (screenHeight < 700) {
      return scaled * 0.9;
    }
    return scaled;
  }

  /// Returns icon size that's responsive
  static double iconSize(double size) {
    final scaled = size.sp;
    final screenWidth = 1.sw;

    // For web, use fixed values
    if (kIsWeb) {
      return size.clamp(12.0, 32.0);
    }

    if (screenWidth < 320) {
      return scaled * 0.85;
    } else if (screenWidth < 360) {
      return scaled * 0.92;
    }
    return scaled;
  }

  /// Returns border radius that's responsive
  static double radius(double radius) {
    final scaled = radius.r;
    final screenWidth = 1.sw;

    // For web, use fixed values
    if (kIsWeb) {
      return radius.clamp(4.0, 24.0);
    }

    if (screenWidth < 320) {
      return scaled * 0.85;
    }
    return scaled;
  }

  /// Check if screen is small (width < 360)
  static bool get isSmallScreen => 1.sw < 360;

  /// Check if screen is very small (width < 320)
  static bool get isVerySmallScreen => 1.sw < 320;

  /// Check if screen is large (width >= 600)
  static bool get isLargeScreen => 1.sw >= 600;

  /// Check if screen is tablet (width >= 768)
  static bool get isTablet => 1.sw >= 768;
}

/// Extension to make responsive calls shorter
extension ResponsiveExtension on num {
  /// Responsive font size
  double get rf => Responsive.fontSize(toDouble());

  /// Responsive width
  double get rw => Responsive.width(toDouble());

  /// Responsive height
  double get rh => Responsive.height(toDouble());

  /// Responsive icon size
  double get ri => Responsive.iconSize(toDouble());

  /// Responsive radius
  double get rr => Responsive.radius(toDouble());
}
