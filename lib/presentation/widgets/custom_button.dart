// ✅ Migrated to new AppTheme system
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.isOutlined = false,
  });

  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final Widget? icon;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          gradient: isOutlined
              ? null
              : LinearGradient(
                  colors: backgroundColor != null
                      ? [backgroundColor!, backgroundColor!.withOpacity(0.8)]
                      : [
                          AppTheme.primary(isDark),
                          AppTheme.primary(isDark).withOpacity(0.8),
                        ],
                ),
          color: isOutlined ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(16.r),
          border: isOutlined
              ? Border.all(
                  color: backgroundColor ?? AppTheme.primary(isDark),
                  width: 2,
                )
              : null,
          boxShadow: isOutlined
              ? null
              : (backgroundColor != null
                  ? [
                      BoxShadow(
                        color: backgroundColor!.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : AppTheme.primaryGlow(isDark, 0.3)),
        ),
        child: isLoading
            ? Center(
                child: SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: isOutlined
                        ? (backgroundColor ?? AppTheme.primary(isDark))
                        : Colors.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    SizedBox(width: 12.w),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: isOutlined
                          ? (backgroundColor ?? AppTheme.primary(isDark))
                          : (textColor ?? Colors.white),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
