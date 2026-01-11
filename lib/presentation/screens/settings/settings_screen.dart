// 🎯 Premium Settings Screen - Editorial Design
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/auth_services.dart';
import '../../../core/theme/app_theme.dart';
import '../../blocs/theme_bloc/theme_bloc.dart';
import '../../blocs/theme_bloc/theme_event.dart';
import '../../blocs/theme_bloc/theme_state.dart';
import '../admin/admin_panel_screen.dart';
import '../auth/auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isAdmin = false;
  double _textSize = 20;
  bool _keepScreenAwake = true;
  bool _autoScroll = false;
  late AnimationController _fadeController;

  bool get _isLargeScreen => MediaQuery.of(context).size.width > 700;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _setupAuthListener();
  }

  void _setupAuthListener() {
    _authService.authStateChanges.listen((User? user) {
      if (mounted) {
        setState(() => _currentUser = user);
        _checkAdminStatus();
      }
    });
    _currentUser = _authService.currentUser;
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    if (_currentUser != null) {
      final isAdmin = await _authService.isAdmin();
      if (mounted) setState(() => _isAdmin = isAdmin);
    } else {
      if (mounted) setState(() => _isAdmin = false);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final backgroundColor = isDark 
        ? const Color(0xFF0F0F0F)
        : const Color(0xFFFAF8F5);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              _buildAppBar(context, isDark),
              _buildProfileSection(context, isDark),
              _buildAppearanceSection(context, isDark),
              _buildReadingSection(context, isDark),
              _buildLibrarySection(context, isDark),
              _buildAccountSection(context, isDark),
              if (_currentUser != null) _buildSignOutSection(context, isDark),
              SliverToBoxAdapter(child: SizedBox(height: _isLargeScreen ? 120 : 100.h)),
            ],
          ),
        ),
      ),
    );
  }

  // Premium App Bar
  Widget _buildAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      key: const ValueKey('settings_app_bar'),
      expandedHeight: _isLargeScreen ? 140 : 120.h,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 40 : 28.w,
          vertical: _isLargeScreen ? 20 : 16.h,
        ),
        centerTitle: false,
        title: Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: _isLargeScreen ? 32 : 28.sp,
            fontWeight: FontWeight.w400,
            color: AppTheme.textPrimary(isDark),
            letterSpacing: -0.8,
          ),
        ).animate(key: const ValueKey('settings_app_bar_animation'), onPlay: (controller) => controller.forward())
          .fadeIn(duration: 600.ms, delay: 200.ms)
          .slideY(begin: -0.1, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }

  // Premium Profile Card
  Widget _buildProfileSection(BuildContext context, bool isDark) {
    final cardColor = isDark ? const Color(0xFF1C1C1C) : Colors.white;
    
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 40 : 28.w,
          vertical: _isLargeScreen ? 24 : 20.h,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (_currentUser == null) {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              }
            },
            borderRadius: BorderRadius.circular(_isLargeScreen ? 20 : 18.r),
            child: Container(
              padding: EdgeInsets.all(_isLargeScreen ? 24 : 20.w),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(_isLargeScreen ? 20 : 18.r),
                border: Border.all(
                  color: AppTheme.separator(isDark).withOpacity(0.4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: _isLargeScreen ? 64 : 60.w,
                    height: _isLargeScreen ? 64 : 60.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _currentUser?.photoURL == null
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.primary(isDark),
                                AppTheme.accent(isDark),
                              ],
                            )
                          : null,
                      image: _currentUser?.photoURL != null
                          ? DecorationImage(
                              image: NetworkImage(_currentUser!.photoURL!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _currentUser?.photoURL == null
                        ? Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: _isLargeScreen ? 32 : 28.sp,
                          )
                        : null,
                  ),
                  SizedBox(width: _isLargeScreen ? 20 : 18.w),
                  
                  // User Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentUser?.displayName ?? 'Sign In',
                          style: TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: _isLargeScreen ? 18 : 17.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary(isDark),
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _currentUser?.email ?? 'Access your cloud library',
                          style: TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: _isLargeScreen ? 14 : 13.sp,
                            color: AppTheme.textSecondary(isDark),
                            letterSpacing: -0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  
                  if (_currentUser == null)
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppTheme.textTertiary(isDark),
                    ),
                ],
              ),
            ),
          ),
        ),
      ).animate(key: const ValueKey('profile_section_animation'), onPlay: (controller) => controller.forward())
        .fadeIn(duration: 600.ms, delay: 300.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
    );
  }

  // Appearance Section
  Widget _buildAppearanceSection(BuildContext context, bool isDark) {
    return _buildSection(
      context,
      isDark,
      title: 'Appearance',
      delay: 400,
      children: [
        _buildThemeSelector(context, isDark),
      ],
    );
  }

  // Reading Experience Section
  Widget _buildReadingSection(BuildContext context, bool isDark) {
    return _buildSection(
      context,
      isDark,
      title: 'Reading Experience',
      delay: 500,
      children: [
        _buildTextSizeControl(context, isDark),
        _buildSectionDivider(isDark),
        _buildSwitchTile(
          context,
          isDark,
          icon: Icons.visibility_outlined,
          title: 'Keep Screen Awake',
          description: 'Prevent display dimming while reading',
          value: _keepScreenAwake,
          onChanged: (v) => setState(() => _keepScreenAwake = v),
        ),
        _buildSectionDivider(isDark),
        _buildSwitchTile(
          context,
          isDark,
          icon: Icons.unfold_more_double_rounded,
          title: 'Auto Scroll Lyrics',
          description: 'Follow along with the music',
          value: _autoScroll,
          onChanged: (v) => setState(() => _autoScroll = v),
        ),
      ],
    );
  }

  // Library Section
  Widget _buildLibrarySection(BuildContext context, bool isDark) {
    return _buildSection(
      context,
      isDark,
      title: 'Library',
      delay: 600,
      children: [
        _buildMenuTile(
          context,
          isDark,
          icon: Icons.favorite_outline_rounded,
          title: 'Favorites',
          subtitle: 'Your saved hymns',
          iconColor: AppTheme.accent(isDark),
          onTap: () {},
        ),
        _buildSectionDivider(isDark),
        _buildMenuTile(
          context,
          isDark,
          icon: Icons.history_rounded,
          title: 'Recently Viewed',
          subtitle: 'Hymns you\'ve read',
          iconColor: AppTheme.primary(isDark),
          onTap: () {},
        ),
        if (_isAdmin) ...[
          _buildSectionDivider(isDark),
          _buildMenuTile(
            context,
            isDark,
            icon: Icons.shield_outlined,
            title: 'Admin Panel',
            subtitle: 'System controls & management',
            iconColor: Colors.amber.shade700,
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
              );
            },
          ),
        ],
      ],
    );
  }

  // Account Section
  Widget _buildAccountSection(BuildContext context, bool isDark) {
    return _buildSection(
      context,
      isDark,
      title: 'Account',
      delay: 700,
      children: [
        _buildMenuTile(
          context,
          isDark,
          icon: Icons.help_outline_rounded,
          title: 'Support Center',
          subtitle: 'Get help & contact us',
          iconColor: AppTheme.primary(isDark),
          onTap: () {},
        ),
        _buildSectionDivider(isDark),
        _buildMenuTile(
          context,
          isDark,
          icon: Icons.info_outline_rounded,
          title: 'About App',
          iconColor: AppTheme.textSecondary(isDark),
          trailing: Text(
            'v2.4.0',
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 14 : 13.sp,
              color: AppTheme.textTertiary(isDark),
            ),
          ),
          onTap: () {},
        ),
      ],
    );
  }

  // Sign Out Section
  Widget _buildSignOutSection(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 40 : 28.w,
          vertical: _isLargeScreen ? 32 : 28.h,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              _handleSignOut();
            },
            borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12.r),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: _isLargeScreen ? 18 : 16.h,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12.r),
                border: Border.all(
                  color: AppTheme.error(isDark).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  'Sign Out',
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: _isLargeScreen ? 16 : 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.error(isDark),
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ).animate(key: const ValueKey('sign_out_section_animation'), onPlay: (controller) => controller.forward())
        .fadeIn(duration: 600.ms, delay: 800.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
    );
  }

  // Section Builder
  Widget _buildSection(
    BuildContext context,
    bool isDark, {
    required String title,
    required List<Widget> children,
    int delay = 0,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 40 : 28.w,
          vertical: _isLargeScreen ? 16 : 14.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: _isLargeScreen ? 8 : 6.w,
                bottom: _isLargeScreen ? 12 : 10.h,
              ),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 11 : 10.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: AppTheme.textTertiary(isDark),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
                borderRadius: BorderRadius.circular(_isLargeScreen ? 18 : 16.r),
                border: Border.all(
                  color: AppTheme.separator(isDark).withOpacity(0.4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Column(children: children),
            ),
          ],
        ),
      ).animate(key: ValueKey('section_${title}_animation'), onPlay: (controller) => controller.forward())
        .fadeIn(duration: 600.ms, delay: delay.ms)
        .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
    );
  }

  // Theme Selector
  Widget _buildThemeSelector(BuildContext context, bool isDark) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.all(_isLargeScreen ? 16 : 14.w),
          child: Container(
            padding: EdgeInsets.all(_isLargeScreen ? 6 : 5.w),
            decoration: BoxDecoration(
              color: AppTheme.background(isDark),
              borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12.r),
            ),
            child: Row(
              children: [
                _buildThemeButton(
                  context,
                  'System',
                  Icons.brightness_auto_rounded,
                  state.themeMode == ThemeMode.system,
                  ThemeMode.system,
                  isDark,
                ),
                SizedBox(width: _isLargeScreen ? 6 : 5.w),
                _buildThemeButton(
                  context,
                  'Light',
                  Icons.light_mode_outlined,
                  state.themeMode == ThemeMode.light,
                  ThemeMode.light,
                  isDark,
                ),
                SizedBox(width: _isLargeScreen ? 6 : 5.w),
                _buildThemeButton(
                  context,
                  'Dark',
                  Icons.dark_mode_outlined,
                  state.themeMode == ThemeMode.dark,
                  ThemeMode.dark,
                  isDark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    ThemeMode mode,
    bool isDark,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            context.read<ThemeBloc>().add(SetThemeMode(mode));
          },
          borderRadius: BorderRadius.circular(_isLargeScreen ? 12 : 10.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.symmetric(
              vertical: _isLargeScreen ? 14 : 12.h,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? const Color(0xFF2A2A2A) : Colors.white)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(_isLargeScreen ? 12 : 10.r),
              border: isSelected
                  ? Border.all(
                      color: AppTheme.separator(isDark).withOpacity(0.3),
                      width: 1,
                    )
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: _isLargeScreen ? 20 : 18.sp,
                  color: isSelected
                      ? AppTheme.primary(isDark)
                      : AppTheme.textSecondary(isDark).withOpacity(0.5),
                ),
                SizedBox(height: _isLargeScreen ? 6 : 5.h),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: _isLargeScreen ? 12 : 11.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? AppTheme.textPrimary(isDark)
                        : AppTheme.textSecondary(isDark).withOpacity(0.5),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Text Size Control
  Widget _buildTextSizeControl(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(_isLargeScreen ? 20 : 18.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reading Text Size',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 15 : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary(isDark),
                  letterSpacing: -0.2,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _isLargeScreen ? 12 : 10.w,
                  vertical: _isLargeScreen ? 6 : 5.h,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary(isDark).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_textSize.toInt()} px',
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: _isLargeScreen ? 13 : 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary(isDark),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: _isLargeScreen ? 16 : 14.h),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              activeTrackColor: AppTheme.primary(isDark),
              inactiveTrackColor: AppTheme.separator(isDark).withOpacity(0.3),
              thumbColor: AppTheme.primary(isDark),
              overlayColor: AppTheme.primary(isDark).withOpacity(0.2),
            ),
            child: Slider(
              value: _textSize,
              min: 14,
              max: 32,
              divisions: 18,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() => _textSize = v);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Switch Tile
  Widget _buildSwitchTile(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: _isLargeScreen ? 20 : 18.w,
        vertical: _isLargeScreen ? 8 : 6.h,
      ),
      leading: Container(
        padding: EdgeInsets.all(_isLargeScreen ? 10 : 9.w),
        decoration: BoxDecoration(
          color: AppTheme.primary(isDark).withOpacity(0.1),
          borderRadius: BorderRadius.circular(_isLargeScreen ? 12 : 10.r),
        ),
        child: Icon(
          icon,
          color: AppTheme.primary(isDark),
          size: _isLargeScreen ? 20 : 18.sp,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'SF Pro Text',
          fontSize: _isLargeScreen ? 15 : 14.sp,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary(isDark),
          letterSpacing: -0.2,
        ),
      ),
      subtitle: Padding(
        padding: EdgeInsets.only(top: 4.h),
        child: Text(
          description,
          style: TextStyle(
            fontFamily: 'SF Pro Text',
            fontSize: _isLargeScreen ? 13 : 12.sp,
            color: AppTheme.textSecondary(isDark),
            letterSpacing: -0.1,
          ),
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        activeColor: AppTheme.primary(isDark),
        onChanged: (v) {
          HapticFeedback.lightImpact();
          onChanged(v);
        },
      ),
    );
  }

  // Menu Tile
  Widget _buildMenuTile(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      contentPadding: EdgeInsets.symmetric(
        horizontal: _isLargeScreen ? 20 : 18.w,
        vertical: _isLargeScreen ? 8 : 6.h,
      ),
      leading: Container(
        padding: EdgeInsets.all(_isLargeScreen ? 10 : 9.w),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(_isLargeScreen ? 12 : 10.r),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: _isLargeScreen ? 20 : 18.sp,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'SF Pro Text',
          fontSize: _isLargeScreen ? 15 : 14.sp,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary(isDark),
          letterSpacing: -0.2,
        ),
      ),
      subtitle: subtitle != null
          ? Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 13 : 12.sp,
                  color: AppTheme.textSecondary(isDark),
                  letterSpacing: -0.1,
                ),
              ),
            )
          : null,
      trailing: trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: _isLargeScreen ? 14 : 12.sp,
            color: AppTheme.textTertiary(isDark),
          ),
    );
  }

  // Section Divider
  Widget _buildSectionDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: _isLargeScreen ? 68 : 64.w,
      endIndent: _isLargeScreen ? 20 : 18.w,
      color: AppTheme.separator(isDark).withOpacity(0.3),
    );
  }

  // Sign Out Handler
  Future<void> _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: AlertDialog(
          backgroundColor: AppTheme.surface(Theme.of(context).brightness == Brightness.dark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_isLargeScreen ? 20 : 18.r),
          ),
          title: Text(
            'Sign Out',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: _isLargeScreen ? 22 : 20.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          content: Text(
            'Are you sure you want to end your session?',
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 15 : 14.sp,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 15 : 14.sp,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                'Sign Out',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 15 : 14.sp,
                  color: AppTheme.error(Theme.of(context).brightness == Brightness.dark),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
    }
  }
}