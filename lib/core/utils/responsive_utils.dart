import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Device type enumeration for responsive design
enum DeviceType {
  mobile,
  tablet,
  desktop,
}

/// Utility class to handle responsive design for all platforms
/// Supports mobile, tablet, desktop, and Chromebook modes
class ResponsiveUtils {
  /// Breakpoints for different device sizes
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  /// Get appropriate design size based on platform
  static Size getDesignSize() {
    if (kIsWeb) {
      // For web, use a larger design size to prevent overflow
      return const Size(1440, 1024); // Desktop screen base size
    } else {
      // For mobile/tablet, use iPhone X as base
      return const Size(375, 812);
    }
  }

  /// Check if current platform is web
  static bool isWeb() => kIsWeb;

  /// Check if current platform is mobile
  static bool isMobile() => !kIsWeb;

  /// Check if running on a desktop platform (Windows, macOS, Linux, ChromeOS)
  static bool isDesktopPlatform() {
    if (kIsWeb) return false;
    try {
      return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    } catch (e) {
      return false;
    }
  }

  /// Get current device type based on screen width
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width < mobileBreakpoint) {
      return DeviceType.mobile;
    } else if (width < tabletBreakpoint) {
      return DeviceType.tablet;
    } else {
      return DeviceType.desktop;
    }
  }

  /// Check if current device is in mobile mode
  static bool isMobileMode(BuildContext context) {
    return getDeviceType(context) == DeviceType.mobile;
  }

  /// Check if current device is in tablet mode
  static bool isTabletMode(BuildContext context) {
    return getDeviceType(context) == DeviceType.tablet;
  }

  /// Check if current device is in desktop mode (including Chromebook)
  static bool isDesktopMode(BuildContext context) {
    return getDeviceType(context) == DeviceType.desktop;
  }

  /// Check if the device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get responsive value based on screen width
  static double getResponsiveWidth(BuildContext context, double mobileWidth) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobileWidth;
      case DeviceType.tablet:
        return mobileWidth * 1.5;
      case DeviceType.desktop:
        return mobileWidth * 2.0;
    }
  }

  /// Get responsive value based on screen height
  static double getResponsiveHeight(
      BuildContext context, double mobileHeight) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobileHeight;
      case DeviceType.tablet:
        return mobileHeight * 1.3;
      case DeviceType.desktop:
        return mobileHeight * 1.5;
    }
  }

  /// Get responsive font size
  static double getResponsiveFontSize(
      BuildContext context, double mobileFontSize) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return mobileFontSize;
      case DeviceType.tablet:
        return mobileFontSize * 1.15;
      case DeviceType.desktop:
        return mobileFontSize * 1.25;
    }
  }

  /// Get maximum content width for responsive layout
  static double getMaxContentWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return screenWidth;
      case DeviceType.tablet:
        return screenWidth * 0.85;
      case DeviceType.desktop:
        // Constrain content width for better readability on large screens
        return screenWidth > 1400 ? 1200 : screenWidth * 0.8;
    }
  }

  /// Get responsive padding based on device type
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case DeviceType.tablet:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
      case DeviceType.desktop:
        return const EdgeInsets.symmetric(horizontal: 48, vertical: 24);
    }
  }

  /// Get number of grid columns based on device type
  static int getGridColumns(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return 1;
      case DeviceType.tablet:
        return 2;
      case DeviceType.desktop:
        return 3;
    }
  }

  /// Get responsive spacing value
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.mobile:
        return baseSpacing;
      case DeviceType.tablet:
        return baseSpacing * 1.5;
      case DeviceType.desktop:
        return baseSpacing * 2;
    }
  }

  /// Check if device has a notch/safe area
  static bool hasNotch(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    return padding.top > 24;
  }

  /// Get safe area padding
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get screen size category for adaptive layouts
  static String getScreenSizeCategory(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width < 360) return 'xsmall';
    if (width < 600) return 'small';
    if (width < 900) return 'medium';
    if (width < 1200) return 'large';
    return 'xlarge';
  }
}
