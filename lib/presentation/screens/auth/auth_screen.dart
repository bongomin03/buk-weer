import 'dart:ui'; // Required for ImageFilter

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';
import '../../blocs/auth_bloc/auth_bloc.dart';
import '../../blocs/auth_bloc/auth_event.dart';
import '../../blocs/auth_bloc/auth_state.dart';
import '../navigation/main_navigation_screen.dart';
import 'email_sign_in_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  void _signInWithGoogle() {
    context.read<AuthBloc>().add(const GoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Cache colors for performance and readability
    final bg = AppTheme.background(isDark);
    final primary = AppTheme.primary(isDark);
    final textPrim = AppTheme.textPrimary(isDark);
    final textSec = AppTheme.textSecondary(isDark);

    return Scaffold(
      backgroundColor: bg,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            // Navigate to main screen after successful authentication
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const MainNavigationScreen(),
              ),
              (route) => false,
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
                behavior: SnackBarBehavior.floating,
                margin: EdgeInsets.all(16.w),
                backgroundColor: AppTheme.error(isDark),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
            );
            context.read<AuthBloc>().add(const AuthErrorDismissed());
          }
        },
        child: Stack(
          children: [
            // 1. Ambient Background Glows
            Positioned(
              top: -100.h,
              right: -100.w,
              child: Container(
                width: 400.w,
                height: 400.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withOpacity(0.15),
                ),
              ).animate().scale(duration: 2000.ms, curve: Curves.easeInOut),
            ),
            Positioned(
              bottom: -50.h,
              left: -50.w,
              child: Container(
                width: 300.w,
                height: 300.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accent(isDark).withOpacity(0.1),
                ),
              ),
            ),
            // Blur Mesh
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),

            // 2. Main Content
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40.h),

                    // Logo & Header Section
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.music_note_rounded,
                              size: 48.sp,
                              color: primary,
                            ),
                          ).animate().scale(
                              duration: 600.ms, curve: Curves.elasticOut),
                          SizedBox(height: 24.h),
                          Text(
                            'Hymnal',
                            style: TextStyle(
                              fontSize: 42.sp,
                              fontWeight: FontWeight.w700,
                              color: textPrim,
                              letterSpacing: -1,
                              height: 1,
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .moveY(begin: 10, end: 0),
                          SizedBox(height: 8.h),
                          Text(
                            'Worship anytime, anywhere.',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              color: textSec.withOpacity(0.8),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 300.ms)
                              .moveY(begin: 10, end: 0),
                        ],
                      ),
                    ),

                    SizedBox(height: 48.h),

                    // Value Props - Redesigned as Horizontal Row for cleaner look
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCompactFeature(
                            isDark, Icons.favorite_border, 'Favorites'),
                        _buildCompactFeature(
                            isDark, Icons.sync_rounded, 'Sync'),
                        _buildCompactFeature(
                            isDark, Icons.offline_pin_outlined, 'Offline'),
                      ],
                    ).animate().fadeIn(delay: 400.ms).moveY(begin: 20, end: 0),

                    SizedBox(height: 64.h),

                    // 3. Actions Section
                    Column(
                      children: [
                        // Google Sign In
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            if (state is AuthLoading) {
                              return _buildLoadingButton(isDark);
                            }
                            return _buildGoogleButton(isDark);
                          },
                        ),

                        SizedBox(height: 16.h),

                        // Email Sign In
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const EmailSignInScreen()),
                          ),
                          child: Container(
                            height: 56.h,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                'Sign in with Email',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 24.h),

                        // Divider with text
                        Row(
                          children: [
                            Expanded(
                                child:
                                    Divider(color: textSec.withOpacity(0.1))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                'or continue as',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: textSec.withOpacity(0.5),
                                ),
                              ),
                            ),
                            Expanded(
                                child:
                                    Divider(color: textSec.withOpacity(0.1))),
                          ],
                        ),

                        SizedBox(height: 24.h),

                        // Guest Mode (Text Button for elegance)
                        TextButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('skip_auth', true);
                            if (mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const MainNavigationScreen()),
                                (route) => false,
                              );
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: textSec,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Guest User',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: textPrim,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Icon(Icons.arrow_forward_rounded,
                                  size: 16.sp, color: textPrim),
                            ],
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 600.ms).moveY(begin: 30, end: 0),

                    SizedBox(height: 40.h),

                    // Terms Footer
                    Center(
                      child: Text(
                        'By continuing you agree to our Terms & Privacy Policy',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: textSec.withOpacity(0.4),
                        ),
                      ),
                    ).animate().fadeIn(delay: 800.ms),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // A cleaner, vertical stack for features that sits inside a glass tile
  Widget _buildCompactFeature(bool isDark, IconData icon, String label) {
    return Container(
      width: 100.w,
      padding: EdgeInsets.symmetric(vertical: 16.h),
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark).withOpacity(0.5),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppTheme.separator(isDark).withOpacity(0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primary(isDark), size: 26.sp),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton(bool isDark) {
    return GestureDetector(
      onTap: _signInWithGoogle,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppTheme.separator(isDark),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/google_logo.png',
              width: 24.w,
              height: 24.w,
            ),
            SizedBox(width: 12.w),
            Text(
              'Continue with Google',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingButton(bool isDark) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Center(
        child: SizedBox(
          width: 24.w,
          height: 24.w,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppTheme.primary(isDark),
          ),
        ),
      ),
    );
  }
}
