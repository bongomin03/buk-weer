// 🎯 Premium Main Navigation - Refined Editorial Design System
import 'dart:ui';
import 'package:buk_weer/presentation/screens/favorites/favorites_screen.dart';
import 'package:buk_weer/presentation/screens/home/home_screen.dart';
import 'package:buk_weer/presentation/screens/settings/settings_screen.dart';
import 'package:buk_weer/presentation/screens/admin/admin_panel_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/services/auth_services.dart';
import '../../../core/theme/app_theme.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isAdmin = false;
  late AnimationController _dockAnimController;

  final List<Widget> _screens = const [
    HomeScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _dockAnimController = AnimationController(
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
    _dockAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      // Only extend body on mobile to allow content behind the glass dock
      extendBody: MediaQuery.of(context).size.width < 768,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 768) {
            return _buildDesktopLayout(context, isDark);
          } else {
            return _buildMobileLayout(context, isDark);
          }
        },
      ),
    );
  }

  // ═══════════════════════ MOBILE LAYOUT ═══════════════════════

  Widget _buildMobileLayout(BuildContext context, bool isDark) {
    return Stack(
      children: [
        // Screens
        IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        
        // Premium Floating Dock (Aligned with SafeArea)
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 16),
            child: _buildFloatingDock(isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingDock(bool isDark) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320), // Tighter constraint for "Island" look
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      decoration: BoxDecoration(
        // Slightly more opaque for better contrast against busy backgrounds
        color: (isDark ? const Color(0xFF1C1C1C) : Colors.white).withOpacity(0.85),
        borderRadius: BorderRadius.circular(40), // More rounded (Pill shape)
        border: Border.all(
          color: AppTheme.separator(isDark).withOpacity(0.2),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDockItem(0, Icons.book_outlined, Icons.book_rounded, 'Library', isDark),
              _buildDockItem(1, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved', isDark),
              _buildDockItem(2, Icons.settings_outlined, Icons.settings_rounded, 'Settings', isDark),
            ],
          ),
        ),
      ),
    ).animate(onPlay: (controller) => controller.forward())
      .fadeIn(duration: 500.ms, delay: 200.ms)
      .slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack);
  }

  Widget _buildDockItem(
    int index,
    IconData inactiveIcon,
    IconData activeIcon,
    String label,
    bool isDark,
  ) {
    final isSelected = _currentIndex == index;
    
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick(); // lighter feedback
            setState(() => _currentIndex = index);
          },
          borderRadius: BorderRadius.circular(32),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              // Active Indicator: Subtle background pill
              color: isSelected
                  ? AppTheme.primary(isDark).withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with subtle scale animation
                AnimatedScale(
                  scale: isSelected ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    isSelected ? activeIcon : inactiveIcon,
                    color: isSelected
                        ? AppTheme.primary(isDark)
                        : AppTheme.textSecondary(isDark).withOpacity(0.6),
                    size: 24,
                  ),
                ),
                // Removed Text label for cleaner "Island" look, 
                // OR keep it but make it conditional/smaller. 
                // Currently kept but polished:
                if (isSelected) ...[
                   SizedBox(height: 4.h),
                   Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary(isDark),
                    ),
                  ).animate().fadeIn(duration: 200.ms),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════ DESKTOP LAYOUT ═══════════════════════

  Widget _buildDesktopLayout(BuildContext context, bool isDark) {
    final backgroundColor = isDark ? const Color(0xFF0F0F0F) : const Color(0xFFFAF8F5);
    final sidebarColor = isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFE);

    return Row(
      children: [
        Container(
          width: 280,
          decoration: BoxDecoration(
            color: sidebarColor,
            border: Border(
              right: BorderSide(
                color: AppTheme.separator(isDark).withOpacity(0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed Header
              _buildDesktopHeader(isDark),

              // Scrollable Navigation Area (Prevents overflow on short screens)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNavSection('Library', [
                        _buildDesktopNavItem(0, 'Hymnal', Icons.book_outlined, Icons.book_rounded, isDark),
                        _buildDesktopNavItem(1, 'Collection', Icons.favorite_border_rounded, Icons.favorite_rounded, isDark),
                      ], isDark, delay: 300),

                      const SizedBox(height: 24),

                      _buildNavSection('Account', [
                        _buildDesktopNavItem(2, 'Settings', Icons.settings_outlined, Icons.settings_rounded, isDark),
                      ], isDark, delay: 400),
                    ],
                  ),
                ),
              ),

              // Fixed Footer area
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isAdmin) ...[
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    _buildDesktopAdminItem(isDark),
                    const SizedBox(height: 16),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                    child: Text(
                      'Version 2.4.0',
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: 11,
                        color: AppTheme.textTertiary(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Content Area
        Expanded(
          child: Container(
            color: backgroundColor,
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buk Weer',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimary(isDark),
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Digital Hymnal',
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 13,
              color: AppTheme.textSecondary(isDark),
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 24),
          Divider(color: AppTheme.separator(isDark).withOpacity(0.3), height: 1),
        ],
      ),
    );
  }

  Widget _buildNavSection(String title, List<Widget> items, bool isDark, {int delay = 0}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 0, 32, 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textTertiary(isDark),
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...items,
      ],
    ).animate().fadeIn(duration: 600.ms, delay: delay.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildDesktopNavItem(int index, String label, IconData inactiveIcon, IconData activeIcon, bool isDark) {
    final isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // No haptic on desktop usually, but ok to keep if web/tablet
            setState(() => _currentIndex = index);
          },
          borderRadius: BorderRadius.circular(12),
          hoverColor: AppTheme.primary(isDark).withOpacity(0.04), // Added subtle hover
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primary(isDark).withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? activeIcon : inactiveIcon,
                  size: 20,
                  color: isSelected ? AppTheme.primary(isDark) : AppTheme.textSecondary(isDark),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? AppTheme.primary(isDark) : AppTheme.textPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ... _buildDesktopAdminItem remains mostly the same, just ensure it fits in the column ...
    Widget _buildDesktopAdminItem(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.accent(isDark).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accent(isDark).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 20, color: AppTheme.accent(isDark)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Admin Panel',
                    style: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accent(isDark),
                    ),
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