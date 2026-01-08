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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetEmail() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            PasswordResetRequested(_emailController.text.trim()),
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
          if (state is PasswordResetSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                    'Check your email for password reset instructions.'),
                behavior: SnackBarBehavior.floating,
                margin: EdgeInsets.all(16.w),
                backgroundColor: AppTheme.success(isDark),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            );
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) Navigator.pop(context);
            });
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
            // 1. Ambient Glows
            Positioned(
              top: -100.h,
              right: 20.w,
              child: Container(
                width: 300.w,
                height: 300.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withOpacity(0.1),
                ),
              ).animate().scale(duration: 2000.ms, curve: Curves.easeInOut),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),

            // 2. Content
            SafeArea(
              child: Column(
                children: [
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
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 32.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 24.h),
                            Text(
                              'Reset Password',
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
                            SizedBox(height: 12.h),
                            Text(
                              'Don\'t worry! It happens. Please enter the email associated with your account.',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppTheme.textSecondary(isDark)
                                    .withOpacity(0.7),
                                height: 1.5,
                              ),
                            )
                                .animate()
                                .fadeIn(delay: 300.ms)
                                .slideY(begin: 0.2, end: 0),
                            SizedBox(height: 48.h),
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
                                .fadeIn(delay: 400.ms)
                                .slideX(begin: -0.1, end: 0),
                            SizedBox(height: 40.h),
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return CustomButton(
                                  text: 'Send Reset Link',
                                  onPressed: _sendResetEmail,
                                  isLoading: state is AuthLoading,
                                );
                              },
                            )
                                .animate()
                                .fadeIn(delay: 500.ms)
                                .slideY(begin: 0.2, end: 0),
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
