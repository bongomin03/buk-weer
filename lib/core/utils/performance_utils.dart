import 'package:flutter/material.dart';

class PerformanceUtils {
  /// Set this to true to force the app into "Low Performance Mode"
  /// useful for testing the fallback UI on high-end devices.
  static const bool _forceLowPerformanceMode = false;

  /// Determines if expensive graphical effects like BackdropFilter
  /// and heavy animations should be enabled.
  static bool shouldEnableBlur(BuildContext context) {
    // 1. If we are forcing low performance mode for testing
    if (_forceLowPerformanceMode) return false;

    // 2. Check if the user has requested "Reduce Motion" in system settings.
    // Users often enable this on older devices to speed them up.
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) return false;

    // 3. Simple Heuristic: High Pixel Density + Android often equals GPU strain
    // on mid-range devices with unsupported pixel formats.
    // Disabling blur on high-DPI Android devices prevents gralloc errors.
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    if (Theme.of(context).platform == TargetPlatform.android && pixelRatio > 2.5) {
      return false;
    }

    return true;
  }

  /// Helper to get a fast, solid background color when blur is disabled.
  /// Usage: color: PerformanceUtils.alternateGlassColor(context, isDark)
  static Color alternateGlassColor(BuildContext context, bool isDark) {
    return isDark
        ? const Color(0xFF1E1E1E).withOpacity(0.95) // Solid dark grey
        : const Color(0xFFF5F5F5).withOpacity(0.95); // Solid off-white
  }
}
