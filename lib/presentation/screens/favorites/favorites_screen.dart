// 🎯 Premium Favorites Screen - Curated Collection
import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../blocs/hymn_bloc/hymn_bloc.dart';
import '../../blocs/hymn_bloc/hymn_event.dart';
import '../../blocs/hymn_bloc/hymn_state.dart';
import '../../widgets/song_card.dart';
import '../home/home_screen.dart';
import '../hymn_detail/hymn_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with RouteAware, TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  // Sort Options
  String _sortBy = 'Recent';
  final List<String> _sortOptions = ['Recent', 'Title', 'Number'];

  StreamSubscription<User?>? _authSubscription;
  bool _isSearchFocused = false;
  double _scrollOffset = 0;
  late AnimationController _fadeController;

  bool get _isLargeScreen => MediaQuery.of(context).size.width > 700;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    context.read<HymnBloc>().add(const WatchFavoriteHymns());

    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((User? user) {
      context.read<HymnBloc>().add(const WatchFavoriteHymns());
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
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {}

  @override
  void didPush() {}

  @override
  void dispose() {
    _authSubscription?.cancel();
    routeObserver.unsubscribe(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF0F0F0F) : const Color(0xFFFAF8F5);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Atmospheric Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.5,
                  colors: [
                    AppTheme.accent(isDark).withOpacity(isDark ? 0.03 : 0.02),
                    backgroundColor,
                  ],
                  stops: const [0, 0.6],
                ),
              ),
            ),
          ),

          // Main Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: CustomScrollView(
                key: const Key('favorites_scroll_view'),
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  _buildHeader(context, isDark, backgroundColor),
                  _buildSearchBar(context, isDark, backgroundColor),
                  _buildFilterBar(context, isDark, backgroundColor),
                  _buildFavoritesList(context, isDark),
                  SliverToBoxAdapter(
                      child: SizedBox(height: _isLargeScreen ? 120 : 100.h)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Premium Header with Dynamic Count
  Widget _buildHeader(BuildContext context, bool isDark, Color bgColor) {
    return BlocBuilder<HymnBloc, HymnState>(
      builder: (context, state) {
        int count = 0;
        if (state is HymnLoaded) count = state.favoriteDisplayHymns.length;

        return SliverAppBar(
          pinned: true,
          expandedHeight: _isLargeScreen ? 140 : 120.h,
          collapsedHeight: _isLargeScreen ? 70 : 60.h,
          toolbarHeight: _isLargeScreen ? 70 : 60.h,
          backgroundColor: bgColor.withOpacity(0.95),
          elevation: 0,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: EdgeInsets.symmetric(
              horizontal: _isLargeScreen ? 40 : 28.w,
              vertical: _isLargeScreen ? 20 : 16.h,
            ),
            expandedTitleScale: 1.2,
            centerTitle: false,
            title: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Favorites',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: _isLargeScreen ? 24 : 20.sp,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textPrimary(isDark),
                    letterSpacing: -0.8,
                  ),
                ),
                SizedBox(width: 8.w),
                // Subtle count indicator
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: count > 0 ? 1.0 : 0.0,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: _isLargeScreen ? 16 : 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary(isDark),
                    ),
                  ),
                ),
              ],
            ),
            background: Padding(
              padding: EdgeInsets.fromLTRB(
                _isLargeScreen ? 40 : 28.w,
                _isLargeScreen ? 80 : 60.h,
                _isLargeScreen ? 40 : 28.w,
                0,
              ),
            ),
          ),
        );
      },
    );
  }

  // Premium Search Bar
  Widget _buildSearchBar(BuildContext context, bool isDark, Color bgColor) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _FavoritesSearchBarDelegate(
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
                color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
                borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 14.r),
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
                  context.read<HymnBloc>().add(
                        SearchHymns(value, source: HymnTab.favorites),
                      );
                  setState(() {});
                },
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  hintText: 'Search your collection...',
                  hintStyle: TextStyle(
                    fontFamily: 'SF Pro Text',
                    color: AppTheme.textTertiary(isDark),
                    fontSize: _isLargeScreen ? 16 : 15.sp,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.2,
                  ),
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(
                      left: _isLargeScreen ? 16 : 14.w,
                      right: _isLargeScreen ? 12 : 10.w,
                    ),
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
                            context.read<HymnBloc>().add(
                                  const SearchHymns('',
                                      source: HymnTab.favorites),
                                );
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: _isLargeScreen ? 16 : 14.w,
                    vertical: _isLargeScreen ? 16 : 14.h,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Filter Bar
  Widget _buildFilterBar(BuildContext context, bool isDark, Color bgColor) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            _isLargeScreen ? 40 : 28.w, 0, _isLargeScreen ? 40 : 28.w, 16.h),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _sortOptions.map((option) {
              final isSelected = _sortBy == option;
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: FilterChip(
                    label: Text(option),
                    labelStyle: TextStyle(
                      fontFamily: 'SF Pro Text',
                      fontSize: 13.sp,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.textSecondary(isDark),
                    ),
                    backgroundColor:
                        isDark ? const Color(0xFF1C1C1C) : Colors.white,
                    selectedColor: AppTheme.primary(isDark),
                    selected: isSelected,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : AppTheme.separator(isDark).withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0),
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() => _sortBy = option);
                        HapticFeedback.selectionClick();
                      }
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // Favorites List with Swipe-to-Dismiss & Staggered Animation
  Widget _buildFavoritesList(BuildContext context, bool isDark) {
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
            child: _buildErrorState(context, state.message, isDark),
          );
        }

        if (state is HymnLoaded) {
          // Sort Logic
          var favorites = List.of(state.favoriteDisplayHymns);
          if (_sortBy == 'Title') {
            favorites.sort((a, b) => a.title.compareTo(b.title));
          } else if (_sortBy == 'Number') {
            favorites.sort((a, b) => a.number.compareTo(b.number));
          }
          // Default 'Recent' relies on original list order

          if (favorites.isEmpty) {
            return SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(context, isDark),
            );
          }

          return SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: _isLargeScreen ? 40 : 28.w,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final hymn = favorites[index];

                  // Staggered Animation Logic
                  final animationDuration = 400 + (index * 50);

                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(
                        milliseconds:
                            animationDuration > 800 ? 800 : animationDuration),
                    curve: Curves.easeOutQuart,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 30 * (1 - value)),
                        child: Opacity(
                          opacity: value,
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: _isLargeScreen ? 16 : 14.h,
                      ),
                      child: Dismissible(
                        key: Key('fav_${hymn.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 20.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isDark
                                ? const Color(0xFF4A4A4A)
                                : const Color(0xFFC0C0C0),
                            gradient: LinearGradient(
                              colors: [
                                (isDark
                                        ? const Color(0xFF4A4A4A)
                                        : const Color(0xFFC0C0C0))
                                    .withOpacity(0.8),
                                isDark
                                    ? const Color(0xFF4A4A4A)
                                    : const Color(0xFFC0C0C0),
                              ],
                            ),
                          ),
                          child: const Icon(Icons.favorite_border,
                              color: Colors.white, size: 28),
                        ),
                        onDismissed: (direction) {
                          // 1. Remove from Favorites
                          context.read<HymnBloc>().add(
                                ToggleFavorite(
                                    hymnId: hymn.id, isFavorite: false),
                              );

                          // 2. Show Undo Snackbar
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${hymn.title} removed from favorites',
                                style:
                                    const TextStyle(fontFamily: 'SF Pro Text'),
                              ),
                              duration: const Duration(seconds: 4),
                              behavior: SnackBarBehavior.floating,
                              width: _isLargeScreen ? 400 : null,
                              backgroundColor: isDark
                                  ? const Color(0xFF333333)
                                  : Colors.black87,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              action: SnackBarAction(
                                label: 'Undo',
                                textColor: AppTheme.accent(isDark),
                                onPressed: () {
                                  context.read<HymnBloc>().add(
                                        ToggleFavorite(
                                            hymnId: hymn.id, isFavorite: true),
                                      );
                                },
                              ),
                            ),
                          );
                          HapticFeedback.mediumImpact();
                        },
                        child: SongCard(
                          hymn: hymn,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        HymnDetailScreen(hymn: hymn),
                                transitionsBuilder: (context, animation,
                                    secondaryAnimation, child) {
                                  const begin = Offset(0.0, 0.03);
                                  const end = Offset.zero;
                                  const curve = Curves.easeOutCubic;
                                  var tween = Tween(begin: begin, end: end)
                                      .chain(CurveTween(curve: curve));
                                  var fadeIn =
                                      Tween<double>(begin: 0.0, end: 1.0);

                                  return SlideTransition(
                                    position: animation.drive(tween),
                                    child: FadeTransition(
                                      opacity: animation.drive(fadeIn),
                                      child: child,
                                    ),
                                  );
                                },
                                transitionDuration:
                                    const Duration(milliseconds: 400),
                              ),
                            );
                          },
                          onFavoriteTap: () {
                            HapticFeedback.selectionClick();
                            context.read<HymnBloc>().add(
                                  ToggleFavorite(
                                    hymnId: hymn.id,
                                    isFavorite: !hymn.isFavorite,
                                  ),
                                );
                          },
                        ),
                      ),
                    ),
                  );
                },
                childCount: favorites.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  // Elegant Empty State
  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _isLargeScreen ? 40 : 32.w,
        vertical: _isLargeScreen ? 60 : 40.h,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(_isLargeScreen ? 36 : 32.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.accent(isDark).withOpacity(isDark ? 0.12 : 0.08),
                  AppTheme.accent(isDark).withOpacity(isDark ? 0.06 : 0.04),
                ],
              ),
              border: Border.all(
                color: AppTheme.separator(isDark).withOpacity(0.3),
              ),
            ),
            child: Icon(
              Icons.favorite_outline_outlined,
              size: _isLargeScreen ? 56 : 48.sp,
              color: AppTheme.textSecondary(isDark).withOpacity(0.6),
            ),
          ),
          SizedBox(height: _isLargeScreen ? 36 : 32.h),
          Text(
            'Your Collection is Empty',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: _isLargeScreen ? 28 : 24.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimary(isDark),
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: _isLargeScreen ? 16 : 14.h),
          Text(
            'Save hymns here for quick access\nduring worship services.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 16 : 15.sp,
              color: AppTheme.textSecondary(isDark),
              height: 1.6,
              letterSpacing: -0.1,
            ),
          ),
          SizedBox(height: _isLargeScreen ? 40 : 36.h),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                // Navigate to home/library
                Navigator.pop(
                    context); // Optional: Assumes this screen is pushed
              },
              borderRadius: BorderRadius.circular(28),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _isLargeScreen ? 28 : 24.w,
                  vertical: _isLargeScreen ? 14 : 12.h,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppTheme.primary(isDark),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_back_rounded,
                      size: _isLargeScreen ? 20 : 18.sp,
                      color: AppTheme.primary(isDark),
                    ),
                    SizedBox(width: _isLargeScreen ? 10 : 8.w),
                    Text(
                      'Explore Hymnal',
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: _isLargeScreen ? 16 : 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary(isDark),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Refined Error State
  Widget _buildErrorState(BuildContext context, String message, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _isLargeScreen ? 40 : 32.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: _isLargeScreen ? 60 : 56.sp,
            color: AppTheme.error(isDark).withOpacity(0.8),
          ),
          SizedBox(height: _isLargeScreen ? 28 : 24.h),
          Text(
            'Unable to Load Collection',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: _isLargeScreen ? 24 : 22.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimary(isDark),
            ),
          ),
          SizedBox(height: _isLargeScreen ? 14 : 12.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 16 : 15.sp,
              color: AppTheme.textSecondary(isDark),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Search Bar Delegate with Blur Effect
class _FavoritesSearchBarDelegate extends SliverPersistentHeaderDelegate {
  _FavoritesSearchBarDelegate({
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
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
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
  bool shouldRebuild(covariant _FavoritesSearchBarDelegate oldDelegate) =>
      height != oldDelegate.height ||
      isDark != oldDelegate.isDark ||
      bgColor != oldDelegate.bgColor;
}
