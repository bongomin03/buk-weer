import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Responsive {
  /// Maximum width for content (like a book page)
  static const double maxContentWidth = 800.0;

  /// Returns true if the screen is wider than a mobile phone
  static bool isTabletOrDesktop(BuildContext context) => 
      MediaQuery.of(context).size.width > 600;

  /// Smart font scaling: Scales on mobile, fixed on Desktop
  static double fontSize(BuildContext context, double size) {
    if (kIsWeb || isTabletOrDesktop(context)) {
      // On desktop, 20px is 20px. We don't want massive text.
      return size; 
    }
    // On mobile, use ScreenUtil
    return size.sp;
  }

  /// Smart padding: Scales on mobile, fixed on Desktop
  static double padding(BuildContext context, double value) {
     if (kIsWeb || isTabletOrDesktop(context)) {
      return value;
    }
    return value.w;
  }

  /// Wraps content in a centered container with max-width
  static Widget constrainedCenter({required Widget child}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: child,
      ),
    );
  }
}