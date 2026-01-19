import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/auth_services.dart';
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

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isAdmin = false;

  // Settings Local State
  double _textSize = 18;
  bool _keepScreenAwake = true;
  bool _autoScroll = false;

  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F1115) : const Color(0xFFF8F9FA),
      body: CustomScrollView(
        key: const Key('settings_scroll_view'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context, isDark),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 32.h),
              child: _buildProfileHero(context, isDark),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
          ),
          _buildSection(
            context,
            isDark,
            title: 'APPEARANCE',
            children: [
              _buildModernThemeSelector(context, isDark),
            ],
          ),
          _buildSection(
            context,
            isDark,
            title: 'READING EXPERIENCE',
            children: [
              _buildTextSizeControl(context, isDark),
              _buildDivider(isDark),
              _buildCustomSwitchTile(
                context,
                isDark,
                icon: Icons.visibility_outlined,
                title: 'Keep Screen Awake',
                description: 'Prevent display from dimming while reading',
                value: _keepScreenAwake,
                onChanged: (v) => setState(() => _keepScreenAwake = v),
              ),
              _buildDivider(isDark),
              _buildCustomSwitchTile(
                context,
                isDark,
                icon: Icons.unfold_more_double_rounded,
                title: 'Auto Scroll Lyrics',
                description: 'Smoothly follow along with the music',
                value: _autoScroll,
                onChanged: (v) => setState(() => _autoScroll = v),
              ),
            ],
          ),
          _buildSection(
            context,
            isDark,
            title: 'LIBRARY',
            children: [
              _buildMenuTile(
                context,
                isDark,
                icon: Icons.favorite_outline_rounded,
                title: 'Favorites',
                color: Colors.redAccent,
                onTap: () {},
              ),
              _buildDivider(isDark),
              _buildMenuTile(
                context,
                isDark,
                icon: Icons.history_rounded,
                title: 'Recently Viewed',
                color: Colors.blueAccent,
                onTap: () {},
              ),
              if (_isAdmin) ...[
                _buildDivider(isDark),
                _buildMenuTile(
                  context,
                  isDark,
                  icon: Icons.shield_outlined,
                  title: 'Admin Panel',
                  subtitle: 'System controls & user management',
                  color: Colors.amber.shade700,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminPanelScreen())),
                ),
              ]
            ],
          ),
          _buildSection(
            context,
            isDark,
            title: 'ACCOUNT',
            children: [
              _buildMenuTile(
                context,
                isDark,
                icon: Icons.help_outline_rounded,
                title: 'Support Center',
                onTap: () {},
              ),
              _buildDivider(isDark),
              _buildMenuTile(
                context,
                isDark,
                icon: Icons.info_outline_rounded,
                title: 'About App',
                trailing: Text('v2.4.0',
                    style: TextStyle(color: Colors.grey, fontSize: 13.sp)),
                onTap: () {},
              ),
            ],
          ),
          if (_currentUser != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
                child: _buildSignOutButton(context, isDark),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: 120.h)),
        ],
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 100.h,
      backgroundColor:
          isDark ? const Color(0xFF0F1115) : const Color(0xFFF8F9FA),
      elevation: 0,
      centerTitle: false,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        title: Text(
          'Settings',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 20.sp,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHero(BuildContext context, bool isDark) {
    final bgColor = isDark ? const Color(0xFF1C1F26) : Colors.white;
    return GestureDetector(
      onTap: () {
        if (_currentUser == null) {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => const AuthScreen()));
        }
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
          border: Border.all(
              color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Container(
              height: 60.w,
              width: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.purple.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                image: _currentUser?.photoURL != null
                    ? DecorationImage(
                        image: NetworkImage(_currentUser!.photoURL!),
                        fit: BoxFit.cover)
                    : null,
              ),
              child: _currentUser?.photoURL == null
                  ? Icon(Icons.person_rounded, color: Colors.white, size: 30.sp)
                  : null,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentUser?.displayName ?? 'Sign In',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    _currentUser?.email ?? 'Access your cloud library',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color:
                          isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14.sp, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, bool isDark,
      {required String title, required List<Widget> children}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 8.w, bottom: 12.h),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1F26) : Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withOpacity(0.05)),
              ),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernThemeSelector(BuildContext context, bool isDark) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.all(12.w),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isDark ? Colors.black26 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                _buildThemeButton(
                    context,
                    'System',
                    Icons.brightness_auto,
                    state.themeMode == ThemeMode.system,
                    ThemeMode.system,
                    isDark),
                _buildThemeButton(
                    context,
                    'Light',
                    Icons.light_mode,
                    state.themeMode == ThemeMode.light,
                    ThemeMode.light,
                    isDark),
                _buildThemeButton(context, 'Dark', Icons.dark_mode,
                    state.themeMode == ThemeMode.dark, ThemeMode.dark, isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeButton(BuildContext context, String label, IconData icon,
      bool isSelected, ThemeMode mode, bool isDark) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          context.read<ThemeBloc>().add(SetThemeMode(mode));
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF323842) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.1), blurRadius: 4)
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 18.sp,
                  color: isSelected ? Colors.blueAccent : Colors.grey),
              SizedBox(height: 4.h),
              Text(label,
                  style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? (isDark ? Colors.white : Colors.black)
                          : Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextSizeControl(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Text Size',
                  style:
                      TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp)),
              Text('${_textSize.toInt()} px',
                  style: const TextStyle(
                      color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(),
              activeTrackColor: Colors.blueAccent,
              inactiveTrackColor: isDark ? Colors.white10 : Colors.black12,
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: _textSize,
              min: 12,
              max: 32,
              onChanged: (v) => setState(() => _textSize = v),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCustomSwitchTile(BuildContext context, bool isDark,
      {required IconData icon,
      required String title,
      required String description,
      required bool value,
      required ValueChanged<bool> onChanged}) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r)),
        child: Icon(icon, color: Colors.blueAccent, size: 20.sp),
      ),
      title: Text(title,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp)),
      subtitle: Text(description,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
      trailing: Switch.adaptive(
        value: value,
        activeColor: Colors.blueAccent,
        onChanged: (v) {
          HapticFeedback.lightImpact();
          onChanged(v);
        },
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, bool isDark,
      {required IconData icon,
      required String title,
      String? subtitle,
      Color? color,
      Widget? trailing,
      required VoidCallback onTap}) {
    return ListTile(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
            color: (color ?? Colors.grey).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r)),
        child: Icon(icon,
            color: color ?? (isDark ? Colors.white70 : Colors.black54),
            size: 20.sp),
      ),
      title: Text(title,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp)),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey))
          : null,
      trailing: trailing ??
          Icon(Icons.arrow_forward_ios_rounded,
              size: 12.sp, color: Colors.grey.withOpacity(0.5)),
    );
  }

  Widget _buildSignOutButton(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
      ),
      child: TextButton(
        onPressed: _handleSignOut,
        style:
            TextButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16.h)),
        child: Text('Sign Out',
            style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp)),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
        height: 1,
        thickness: 0.5,
        indent: 60.w,
        endIndent: 20.w,
        color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05));
  }

  Future<void> _handleSignOut() async {
    // Logic remains the same, but you could apply a modern blurred background to the dialog
    final confirm = await showGeneralDialog<bool>(
        context: context,
        barrierDismissible: true,
        barrierLabel: '',
        pageBuilder: (_, __, ___) => const SizedBox(),
        transitionBuilder: (ctx, anim1, anim2, child) {
          return BackdropFilter(
            filter: ImageFilter.blur(
                sigmaX: 4 * anim1.value, sigmaY: 4 * anim1.value),
            child: FadeTransition(
              opacity: anim1,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r)),
                title: const Text('Sign Out'),
                content:
                    const Text('Are you sure you want to end your session?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Sign Out',
                          style: TextStyle(color: Colors.redAccent))),
                ],
              ),
            ),
          );
        });

    if (confirm == true) {
      await _authService.signOut();
    }
  }
}
