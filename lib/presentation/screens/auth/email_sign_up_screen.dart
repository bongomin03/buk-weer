import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../blocs/auth_bloc/auth_bloc.dart';
import '../../blocs/auth_bloc/auth_event.dart';
import '../../blocs/auth_bloc/auth_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'email_sign_in_screen.dart';

class EmailSignUpScreen extends StatefulWidget {
  const EmailSignUpScreen({super.key});

  @override
  State<EmailSignUpScreen> createState() => _EmailSignUpScreenState();
}

class _EmailSignUpScreenState extends State<EmailSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _signUp() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            SignUpRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
              displayName: _displayNameController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppTheme.primary(isDark);

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppTheme.error(isDark),
              ),
            );
            context.read<AuthBloc>().add(const AuthErrorDismissed());
          }
        },
        child: Stack(
          children: [
            // 1. Ambient Background
            Positioned(
              top: -80.h,
              right: -80.w,
              child: Container(
                width: 350.w,
                height: 350.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.tertiary(isDark).withOpacity(0.12),
                ),
              ).animate().scale(duration: 2500.ms, curve: Curves.easeInOut),
            ),
            Positioned(
              bottom: 50.h,
              left: -50.w,
              child: Container(
                width: 300.w,
                height: 300.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withOpacity(0.1),
                ),
              ),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),

            // 2. Content
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: AppTheme.surface(isDark).withOpacity(0.5),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    AppTheme.separator(isDark).withOpacity(0.5),
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: AppTheme.textPrimary(isDark),
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms),

                  // Form
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 16.h),
                            Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary(isDark),
                                letterSpacing: -1,
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 200.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 8.h),
                            Text(
                              'Join us to save your favorite hymns.',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.7),
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 300.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 32.h),
                            CustomTextField(
                              controller: _displayNameController,
                              label: 'Full Name',
                              hint: 'John Doe',
                              keyboardType: TextInputType.name,
                              validator: Validators.validateDisplayName,
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.5),
                                size: 20.sp,
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 400.ms)
                                .slideX(begin: -0.1, end: 0),
                            SizedBox(height: 20.h),
                            CustomTextField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'name@example.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.validateEmail,
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.5),
                                size: 20.sp,
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 500.ms)
                                .slideX(begin: -0.1, end: 0),
                            SizedBox(height: 20.h),
                            CustomTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: '••••••••',
                              obscureText: _obscurePassword,
                              validator: Validators.validatePassword,
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.5),
                                size: 20.sp,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.textSecondary(isDark)
                                      .withOpacity(0.5),
                                  size: 20.sp,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 600.ms)
                                .slideX(begin: -0.1, end: 0),
                            SizedBox(height: 20.h),
                            CustomTextField(
                              controller: _confirmPasswordController,
                              label: 'Confirm Password',
                              hint: '••••••••',
                              obscureText: _obscureConfirmPassword,
                              validator: (value) =>
                                  Validators.validateConfirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.5),
                                size: 20.sp,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.textSecondary(isDark)
                                      .withOpacity(0.5),
                                  size: 20.sp,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 700.ms)
                                .slideX(begin: -0.1, end: 0),
                            SizedBox(height: 40.h),
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return CustomButton(
                                  text: 'Create Account',
                                  onPressed: _signUp,
                                  isLoading: state is AuthLoading,
                                );
                              },
                            )
                                .animate()
                                .fadeIn(delay: 800.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 32.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppTheme.textSecondary(isDark),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const EmailSignInScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Sign In',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: primary,
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(delay: 900.ms),
                            SizedBox(height: 24.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
