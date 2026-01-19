// ✅ Migrated to new AppTheme system
import 'dart:ui'; // Required for Glassmorphism
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/auth_services.dart';
import '../../../core/theme/app_theme.dart';
import '../admin/admin_panel_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../settings/settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isAdmin = false;

  // Cache screens
  final List<Widget> _screens = const [
    HomeScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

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
      if (mounted) {
        setState(() => _isAdmin = isAdmin);
      }
    } else {
      if (mounted) {
        setState(() => _isAdmin = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Theme Detection
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }

        // Check if we can pop the current navigator
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }

        // If we're not on the home tab, go to home
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return;
        }

        // If we're on home and can't pop, exit the app
        await SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: AppTheme.background(isDark),
        extendBody: true, // Allows content to flow behind the glass dock
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            // Desktop/Tablet Breakpoint
            if (constraints.maxWidth >= 768) {
              return _buildDesktopLayout(context, isDark);
            } else {
              return _buildMobileLayout(context, isDark);
            }
          },
        ),
      ),
    );
  }

  // ───────────────────────────── MOBILE LAYOUT ─────────────────────────────

  Widget _buildMobileLayout(BuildContext context, bool isDark) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Main Content
        IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),

        // 3. The "Island" Dock
        Positioned(
          left: 32.w,
          right: 32.w,
          bottom: 32.h,
          child: RepaintBoundary(
            child: _buildGlassDock(isDark),
          ),
        ).animate().slideY(
              begin: 1.2,
              end: 0,
              duration: 800.ms,
              curve: Curves.easeOutQuart,
            ),
      ],
    );
  }

  Widget _buildGlassDock(bool isDark) {
    // Dock visual logic
    // Light Mode: White Frost
    // Dark Mode: Dark Grey Frost (Semantic Card color)
    final dockColor = AppTheme.secondaryBg(isDark).withOpacity(0.85);

    return ClipRRect(
      borderRadius: BorderRadius.circular(40), // Fully rounded capsule
      child: BackdropFilter(
        filter: ImageFilter.blur(
            sigmaX: 20, sigmaY: 20), // Heavier blur for "Frosted" look
        child: Container(
          height: 72.h,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            color: dockColor,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: AppTheme.separator(isDark),
            ),
            // Custom shadow for the floating dock (stronger than cards)
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDockItem(
                isDark,
                0,
                Icons.library_music_rounded,
                Icons.library_music_outlined,
              ),
              _buildDockItem(
                isDark,
                1,
                Icons.favorite_rounded,
                Icons.favorite_border_rounded,
                hasBadge: true,
              ),
              _buildDockItem(
                isDark,
                2,
                Icons.settings_rounded,
                Icons.settings_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDockItem(
      bool isDark, int index, IconData activeIcon, IconData inactiveIcon,
      {bool hasBadge = false}) {
    final isSelected = _currentIndex == index;
    final activeColor = AppTheme.primary(isDark);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_currentIndex != index) {
            setState(() => _currentIndex = index);
            HapticFeedback.lightImpact();
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: Colors.transparent, // Hitbox expansion
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: 300.ms,
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      // Subtle tint behind active icon
                      color: isSelected
                          ? activeColor.withOpacity(0.1)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSelected ? activeIcon : inactiveIcon,
                      size: 24.sp,
                      color: isSelected
                          ? activeColor
                          : AppTheme.textSecondary(isDark).withOpacity(0.6),
                    ),
                  ),
                  if (hasBadge && index == 1) // Logic for Favorites Badge
                    Positioned(
                      top: 10.h,
                      right: 10.w,
                      child: Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: AppTheme.accent(
                              isDark), // Use Semantic Accent (Berry/Purple)
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.secondaryBg(
                                isDark), // Matches dock background
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────── DESKTOP LAYOUT ─────────────────────────────

  Widget _buildDesktopLayout(BuildContext context, bool isDark) {
    return Row(
      children: [
        // 1. Sidebar (Acrylic Rail)
        RepaintBoundary(
          child: Container(
            width: 280.w,
            decoration: BoxDecoration(
              // Use semantic card color for sidebar
              color: AppTheme.surface(isDark),
              border: Border(
                right: BorderSide(
                  color: AppTheme.separator(isDark),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(28.w, 40.h, 28.w, 32.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: AppTheme.primary(isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.auto_stories_rounded,
                            color: Colors.white, size: 20.sp),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Buk Weer',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary(isDark),
                            ),
                      ),
                    ],
                  ),
                ),

                // Navigation Items
                _buildDesktopRailItem(
                    isDark, 0, 'Library', Icons.library_music_rounded),
                _buildDesktopRailItem(
                    isDark, 1, 'Favorites', Icons.favorite_rounded,
                    hasBadge: true),
                _buildDesktopRailItem(
                    isDark, 2, 'Settings', Icons.settings_rounded),

                const Spacer(),

                // Admin Tool - Only visible for admins
                if (_isAdmin)
                  _buildDesktopRailItem(isDark, 99, 'Admin Panel',
                      Icons.admin_panel_settings_outlined,
                      isAction: true,
                      onTapOverride: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AdminPanelScreen()))),

                Padding(
                  padding: EdgeInsets.all(28.w),
                  child: Text(
                    'Version 2.4.0',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.textSecondary(isDark).withOpacity(0.5),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Content
        Expanded(
          child: _screens[_currentIndex],
        ),
      ],
    );
  }

  Widget _buildDesktopRailItem(
      bool isDark, int index, String label, IconData icon,
      {bool hasBadge = false,
      bool isAction = false,
      VoidCallback? onTapOverride}) {
    final isSelected = _currentIndex == index;
    final primaryColor = AppTheme.primary(isDark);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTapOverride ?? () => setState(() => _currentIndex = index),
          borderRadius: BorderRadius.circular(12),
          hoverColor: primaryColor.withOpacity(0.05),
          child: AnimatedContainer(
            duration: 200.ms,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? primaryColor.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20.sp,
                  color: isSelected
                      ? primaryColor
                      : AppTheme.textSecondary(isDark),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? primaryColor
                              : AppTheme.textSecondary(isDark),
                        ),
                  ),
                ),
                if (hasBadge)
                  Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: AppTheme.accent(isDark), // Use Berry/Purple
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
