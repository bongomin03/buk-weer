// 🎯 Premium Hymnal Library - Editorial Design System
import 'dart:ui';
import 'package:buk_weer/presentation/screens/hymn_detail/hymn_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../blocs/hymn_bloc/hymn_bloc.dart';
import '../../blocs/hymn_bloc/hymn_event.dart';
import '../../blocs/hymn_bloc/hymn_state.dart';
import '../../widgets/song_card.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware, TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;
  double _scrollOffset = 0;
  late AnimationController _headerAnimController;

  bool get _isLargeScreen => MediaQuery.of(context).size.width > 700;

  @override
  void initState() {
    super.initState();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HymnBloc>().add(const WatchHymns());
    });
    
    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
    });
    
    _scrollController.addListener(() {
      setState(() => _scrollOffset = _scrollController.offset);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void didPopNext() {
    final currentState = context.read<HymnBloc>().state;
    if (currentState is! HymnLoaded || currentState.hymns.isEmpty) {
      context.read<HymnBloc>().add(const WatchHymns());
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    _headerAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Premium color palette - warm, sophisticated tones
    final backgroundColor = isDark 
        ? const Color(0xFF0F0F0F)  // Rich charcoal
        : const Color(0xFFFAF8F5); // Warm off-white (paper-like)
    
    final accentGradient = isDark
        ? [const Color(0xFF1A1612), backgroundColor]
        : [const Color(0xFFF5F0E8), backgroundColor];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: Stack(
          children: [
            // 1. Atmospheric Background - Layered depth
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.5,
                    colors: accentGradient,
                    stops: const [0, 0.6],
                  ),
                ),
              ),
            ),
            
            // 2. Subtle paper texture overlay (disabled - asset not available)
            // Positioned.fill(
            //   child: Opacity(
            //     opacity: isDark ? 0.02 : 0.03,
            //     child: Image.asset(
            //       'assets/paper_texture.png',
            //       repeat: ImageRepeat.repeat,
            //       fit: BoxFit.none,
            //       errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            //     ),
            //   ),
            // ),

            // 3. Main Content - Editorial Layout
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    _buildMasthead(context, isDark, backgroundColor),
                    _buildSearchSection(context, isDark, backgroundColor),
                    _buildSectionDivider(isDark),
                    _buildHymnList(context, isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Premium Masthead - Magazine-style header
  Widget _buildMasthead(BuildContext context, bool isDark, Color bgColor) {
    final headerOpacity = (_scrollOffset / 100).clamp(0.0, 1.0);
    
    return SliverAppBar(
      expandedHeight: _isLargeScreen ? 180 : 160.h,
      collapsedHeight: _isLargeScreen ? 72 : 64.h,
      backgroundColor: bgColor.withOpacity(0.7 + (headerOpacity * 0.3)),
      elevation: 0,
      pinned: true,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 20 * headerOpacity, 
            sigmaY: 20 * headerOpacity,
          ),
          child: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(
              horizontal: _isLargeScreen ? 40 : 28.w,
              vertical: _isLargeScreen ? 20 : 16.h,
            ),
            expandedTitleScale: 1.0,
            centerTitle: false,
            title: AnimatedBuilder(
              animation: _headerAnimController,
              builder: (context, child) {
                final progress = _scrollOffset / 100;
                final isCollapsed = progress > 0.5;
                
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Title
                    Text(
                      'Hymnal',
                      style: TextStyle(
                        fontFamily: 'Georgia', // Classic serif
                        fontSize: isCollapsed 
                            ? (_isLargeScreen ? 20 : 18.sp)
                            : (_isLargeScreen ? 38 : 32.sp),
                        fontWeight: FontWeight.w300,
                        color: AppTheme.textPrimary(isDark),
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ).animate(onPlay: (controller) => controller.forward())
                      .fadeIn(duration: 600.ms, delay: 200.ms)
                      .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),
                    
                    // Subtitle - fades out on collapse
                    if (!isCollapsed) ...[
                      SizedBox(height: _isLargeScreen ? 8 : 6.h),
                      Text(
                        'Sacred Songs & Hymns',
                        style: TextStyle(
                          fontFamily: 'SF Pro Text',
                          fontSize: _isLargeScreen ? 15 : 13.sp,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary(isDark),
                          letterSpacing: 0.3,
                        ),
                      ).animate(onPlay: (controller) => controller.forward())
                        .fadeIn(duration: 600.ms, delay: 400.ms)
                        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
                    ],
                  ],
                );
              },
            ),
            background: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.separator(isDark).withOpacity(0.3),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: _isLargeScreen ? 32 : 20.w),
          child: _buildActionButton(
            context,
            isDark,
            icon: Icons.tune_rounded,
            onPressed: () => _showFilterOptions(context, isDark),
          ).animate(onPlay: (controller) => controller.forward())
            .fadeIn(duration: 600.ms, delay: 600.ms)
            .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
        ),
      ],
    );
  }

  // Refined Search Section
  Widget _buildSearchSection(BuildContext context, bool isDark, Color bgColor) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SearchBarDelegate(
        height: _isLargeScreen ? 92 : 88.h,
        isDark: isDark,
        bgColor: bgColor,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 840),
            padding: EdgeInsets.symmetric(
              horizontal: _isLargeScreen ? 40 : 28.w,
              vertical: _isLargeScreen ? 16 : 14.h,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: isDark 
                    ? const Color(0xFF1C1C1C)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isSearchFocused
                      ? AppTheme.primary(isDark).withOpacity(0.4)
                      : AppTheme.separator(isDark).withOpacity(0.6),
                  width: _isSearchFocused ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : Colors.black12)
                        .withOpacity(_isSearchFocused ? 0.15 : 0.05),
                    blurRadius: _isSearchFocused ? 16 : 8,
                    offset: const Offset(0, 4),
                    spreadRadius: _isSearchFocused ? 1 : 0,
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  color: AppTheme.textPrimary(isDark),
                  fontSize: _isLargeScreen ? 16 : 15.sp,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.2,
                ),
                onChanged: (value) {
                  context.read<HymnBloc>().add(SearchHymns(value));
                  setState(() {});
                },
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  hintText: 'Search by number, title, or lyrics...',
                  hintStyle: TextStyle(
                    fontFamily: 'SF Pro Text',
                    color: AppTheme.textTertiary(isDark),
                    fontSize: _isLargeScreen ? 16 : 15.sp,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.2,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(
                      Icons.search_rounded,
                      color: _isSearchFocused
                          ? AppTheme.primary(isDark)
                          : AppTheme.textSecondary(isDark),
                      size: 22,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 50),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppTheme.textSecondary(isDark),
                          ),
                          onPressed: () {
                            _searchController.clear();
                            context.read<HymnBloc>().add(const SearchHymns(''));
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ).animate(onPlay: (controller) => controller.forward())
              .fadeIn(duration: 600.ms, delay: 300.ms)
              .slideY(begin: -0.1, end: 0, curve: Curves.easeOutCubic),
          ),
        ),
      ),
    );
  }

  // Editorial section divider
  Widget _buildSectionDivider(bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 40 : 28.w,
          vertical: _isLargeScreen ? 24 : 20.h,
        ),
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppTheme.separator(isDark).withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ).animate(onPlay: (controller) => controller.forward())
          .fadeIn(duration: 800.ms, delay: 500.ms)
          .scale(begin: const Offset(0.8, 1), curve: Curves.easeOutCubic),
      ),
    );
  }

  // Premium Hymn List
  Widget _buildHymnList(BuildContext context, bool isDark) {
    return BlocBuilder<HymnBloc, HymnState>(
      builder: (context, state) {
        if (state is HymnLoading) {
          return SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(
                color: AppTheme.primary(isDark),
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (state is HymnError) {
          return SliverFillRemaining(
            child: _buildErrorState(state.message, isDark),
          );
        }

        if (state is HymnLoaded) {
          final hymns = state.homeDisplayHymns;
          if (hymns.isEmpty) {
            return SliverFillRemaining(child: _buildEmptyState(isDark));
          }

          return SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: _isLargeScreen ? 40 : 28.w,
            ).copyWith(
              bottom: _isLargeScreen ? 120 : 100.h,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final hymn = hymns[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: _isLargeScreen ? 16 : 14.h,
                    ),
                    child: SongCard(
                      hymn: hymn,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                HymnDetailScreen(hymn: hymn),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              const begin = Offset(0.0, 0.03);
                              const end = Offset.zero;
                              const curve = Curves.easeOutCubic;
                              var tween = Tween(begin: begin, end: end)
                                  .chain(CurveTween(curve: curve));
                              var fadeIn = Tween<double>(begin: 0.0, end: 1.0);
                              
                              return SlideTransition(
                                position: animation.drive(tween),
                                child: FadeTransition(
                                  opacity: animation.drive(fadeIn),
                                  child: child,
                                ),
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 400),
                          ),
                        );
                      },
                      onFavoriteTap: () {
                        HapticFeedback.selectionClick();
                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Sign in to save favorites'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppTheme.surface(isDark),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        context.read<HymnBloc>().add(
                              ToggleFavorite(
                                hymnId: hymn.id,
                                isFavorite: !hymn.isFavorite,
                              ),
                            );
                      },
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: 500.ms,
                        delay: (50 * (index % 6)).ms,
                      )
                      .slideY(
                        begin: 0.05,
                        end: 0,
                        duration: 500.ms,
                        delay: (50 * (index % 6)).ms,
                        curve: Curves.easeOutCubic,
                      );
                },
                childCount: hymns.length,
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  // Elegant Empty State
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.surface(isDark).withOpacity(0.5),
              border: Border.all(
                color: AppTheme.separator(isDark).withOpacity(0.3),
              ),
            ),
            child: Icon(
              Icons.book_outlined,
              size: 48,
              color: AppTheme.textSecondary(isDark).withOpacity(0.6),
            ),
          ),
          SizedBox(height: _isLargeScreen ? 28 : 24.h),
          Text(
            'No Hymns Found',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: _isLargeScreen ? 24 : 22.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimary(isDark),
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: _isLargeScreen ? 12 : 10.h),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 15 : 14.sp,
              color: AppTheme.textSecondary(isDark),
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (controller) => controller.forward())
        .fadeIn(duration: 600.ms)
        .scale(
          begin: const Offset(0.9, 0.9),
          curve: Curves.easeOutBack,
        );
  }

  // Refined Error State
  Widget _buildErrorState(String message, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _isLargeScreen ? 40 : 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: AppTheme.error(isDark).withOpacity(0.8),
            ),
            SizedBox(height: _isLargeScreen ? 24 : 20.h),
            Text(
              'Something went wrong',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: _isLargeScreen ? 22 : 20.sp,
                fontWeight: FontWeight.w400,
                color: AppTheme.textPrimary(isDark),
              ),
            ),
            SizedBox(height: _isLargeScreen ? 12 : 10.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'SF Pro Text',
                fontSize: _isLargeScreen ? 15 : 14.sp,
                color: AppTheme.textSecondary(isDark),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Premium Action Button
  Widget _buildActionButton(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        border: Border.all(
          color: AppTheme.separator(isDark).withOpacity(0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: AppTheme.textPrimary(isDark),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 44,
        ),
      ),
    );
  }

  // Filter Options Modal
  void _showFilterOptions(BuildContext context, bool isDark) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.surface(isDark),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: EdgeInsets.only(
          top: 24,
          left: 24,
          right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.separator(isDark),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sort & Filter',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 24,
                fontWeight: FontWeight.w400,
                color: AppTheme.textPrimary(isDark),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 24),
            // Filter options would go here
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// Custom Search Bar Delegate with Blur Effect
class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  _SearchBarDelegate({
    required this.height,
    required this.child,
    required this.isDark,
    required this.bgColor,
  });
  
  final double height;
  final Widget child;
  final bool isDark;
  final Color bgColor;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final blurIntensity = (shrinkOffset / height * 20).clamp(0, 20).toDouble();
    
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurIntensity,
          sigmaY: blurIntensity,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.8 + (shrinkOffset / height * 0.2)),
            border: Border(
              bottom: BorderSide(
                color: AppTheme.separator(isDark).withOpacity(
                  (shrinkOffset / height * 0.3).clamp(0, 0.3),
                ),
                width: 0.5,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  double get maxExtent => height;
  
  @override
  double get minExtent => height;
  
  @override
  bool shouldRebuild(covariant _SearchBarDelegate oldDelegate) =>
      height != oldDelegate.height || 
      isDark != oldDelegate.isDark ||
      bgColor != oldDelegate.bgColor;
}