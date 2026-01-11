// 🎯 Premium Favorites Screen - Refined Editorial Design
import 'dart:async';
import 'dart:ui';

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
import '../hymn_detail/hymn_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with RouteAware, TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  String _sortBy = 'Recent';
  StreamSubscription<User?>? _authSubscription;
  bool _isSearchFocused = false;

  // Simplified responsive check
  bool get _isLargeScreen => MediaQuery.of(context).size.width > 768;

  @override
  void initState() {
    super.initState();
    context.read<HymnBloc>().add(const WatchFavoriteHymns());
    
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (mounted) context.read<HymnBloc>().add(const WatchFavoriteHymns());
    });
    
    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = AppTheme.background(isDark);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // 1. Subtle Ambient Background (Less noise than before)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.surface(isDark).withOpacity(0.5),
                    backgroundColor,
                  ],
                  stops: const [0, 0.3],
                ),
              ),
            ),
          ),

          // 2. Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800), // Tighter constraint for readability
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  _buildHeader(context, isDark),
                  _buildSearchBar(context, isDark),
                  _buildSortSection(context, isDark),
                  _buildFavoritesList(context, isDark),
                  // Bottom padding for navigation dock
                  SliverToBoxAdapter(child: SizedBox(height: 120.h)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _isLargeScreen ? 0 : 24.w, // Align with content on large screens
          _isLargeScreen ? 60 : 60.h,
          _isLargeScreen ? 0 : 24.w,
          24.h,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Collection',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textPrimary(isDark),
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.05, end: 0),
                
                SizedBox(height: 8.h),
                
                BlocBuilder<HymnBloc, HymnState>(
                  builder: (context, state) {
                    final count = (state is HymnLoaded) ? state.favoriteDisplayHymns.length : 0;
                    return Text(
                      '$count saved hymns',
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: 15.sp,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    );
                  },
                ).animate().fadeIn(delay: 200.ms),
              ],
            ),
            
            // Replaced the heavy icon container with a simple, elegant icon
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Icon(
                Icons.bookmark_added_outlined,
                color: AppTheme.accent(isDark).withOpacity(0.8),
                size: 28.sp,
              ).animate().fadeIn(delay: 400.ms).scale(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 0 : 24.w,
          vertical: 16.h,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            // Softer filled style (iOS style)
            color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF2F2F7),
            borderRadius: BorderRadius.circular(12),
            // Only show border/ring when focused
            border: Border.all(
              color: _isSearchFocused 
                  ? AppTheme.primary(isDark).withOpacity(0.5) 
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              color: AppTheme.textPrimary(isDark),
              fontSize: 16.sp,
            ),
            onChanged: (value) {
              context.read<HymnBloc>().add(SearchHymns(value, source: HymnTab.favorites));
            },
            decoration: InputDecoration(
              hintText: 'Search collection...',
              hintStyle: TextStyle(
                color: AppTheme.textSecondary(isDark).withOpacity(0.5),
                fontSize: 16.sp,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: _isSearchFocused ? AppTheme.primary(isDark) : AppTheme.textSecondary(isDark),
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.cancel, size: 18, color: AppTheme.textSecondary(isDark)),
                      onPressed: () {
                        _searchController.clear();
                        context.read<HymnBloc>().add(const SearchHymns('', source: HymnTab.favorites));
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
            ),
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
      ),
    );
  }

  Widget _buildSortSection(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 0 : 24.w, 
          vertical: 16.h
        ),
        child: SizedBox(
          height: 36.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildSortChip(context, 'Recent', isDark),
              SizedBox(width: 12.w),
              _buildSortChip(context, 'A-Z', isDark),
              SizedBox(width: 12.w),
              _buildSortChip(context, 'Number', isDark),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 400.ms),
    );
  }

  Widget _buildSortChip(BuildContext context, String label, bool isDark) {
    final isSelected = _sortBy == label;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _sortBy = label);
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            // Subtle fill instead of border for a cleaner look
            color: isSelected
                ? AppTheme.primary(isDark)
                : AppTheme.surface(isDark).withOpacity(isDark ? 0.1 : 1.0), // solid or subtle
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark && !isSelected 
                  ? Colors.white10 
                  : Colors.transparent, // Minimal border only in dark mode
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected 
                  ? (isDark ? Colors.black : Colors.white) // High contrast text on active
                  : AppTheme.textSecondary(isDark),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesList(BuildContext context, bool isDark) {
    return BlocBuilder<HymnBloc, HymnState>(
      builder: (context, state) {
        if (state is HymnLoaded) {
          final favorites = state.favoriteDisplayHymns;
          if (favorites.isEmpty) return SliverFillRemaining(child: _buildEmptyState(context, isDark));

          return SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: _isLargeScreen ? 0 : 24.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final hymn = favorites[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: SongCard(
                      hymn: hymn,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => HymnDetailScreen(hymn: hymn)),
                        );
                      },
                      onFavoriteTap: () {
                        context.read<HymnBloc>().add(
                          ToggleFavorite(hymnId: hymn.id, isFavorite: !hymn.isFavorite)
                        );
                      },
                    ),
                  ).animate().fadeIn(delay: (30 * index).ms).slideY(begin: 0.1, end: 0);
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

  // Simplified Elegant Empty State
  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_outline_rounded,
            size: 48.sp,
            color: AppTheme.textTertiary(isDark),
          ),
          SizedBox(height: 16.h),
          Text(
            'Your Collection is Empty',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 20.sp,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }
}