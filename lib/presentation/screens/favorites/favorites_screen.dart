// ✅ Migrated to new AppTheme system
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../blocs/hymn_bloc/hymn_bloc.dart';
import '../../blocs/hymn_bloc/hymn_event.dart';
import '../../blocs/hymn_bloc/hymn_state.dart';
import '../../widgets/song_card.dart';
import '../home/home_screen.dart'; // For routeObserver
import '../hymn_detail/hymn_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with RouteAware {
  final TextEditingController _searchController = TextEditingController();
  String _sortBy = 'Recent';
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    context.read<HymnBloc>().add(const WatchFavoriteHymns());
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((User? user) {
      context.read<HymnBloc>().add(const WatchFavoriteHymns());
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background(isDark),
              AppTheme.background(isDark).withOpacity(0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.rw, 12.rh, 20.rw, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Favorites',
                                style: TextStyle(
                                  fontSize: 32.rf,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary(isDark),
                                  letterSpacing: -1,
                                  height: 1.1,
                                ),
                              ),
                              SizedBox(height: 4.rh),
                              BlocBuilder<HymnBloc, HymnState>(
                                builder: (context, state) {
                                  if (state is HymnLoaded) {
                                    return Text(
                                      '${state.favoriteDisplayHymns.length} hymns',
                                      style: TextStyle(
                                        fontSize: 13.rf,
                                        color: AppTheme.textSecondary(isDark),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ],
                          ),
                          Container(
                            width: 40.rw,
                            height: 40.rw,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.accent(isDark).withOpacity(0.2),
                                  AppTheme.accent(isDark).withOpacity(0.1),
                                ],
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.accent(isDark).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: AppTheme.accent(isDark),
                              size: 18.ri,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms).slideX(
                            begin: -0.1,
                            end: 0,
                            curve: Curves.easeOut,
                          ),
                      SizedBox(height: 20.rh),

                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryBg(isDark),
                          borderRadius: BorderRadius.circular(14.rr),
                          border: Border.all(
                            color: AppTheme.separator(isDark),
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(
                            color: AppTheme.textPrimary(isDark),
                            fontSize: 15.rf,
                            fontWeight: FontWeight.w500,
                          ),
                          onChanged: (value) {
                            context.read<HymnBloc>().add(
                                SearchHymns(value, source: HymnTab.favorites));
                          },
                          decoration: InputDecoration(
                            hintText: 'Search favorites...',
                            hintStyle: TextStyle(
                              color: AppTheme.textTertiary(isDark),
                              fontSize: 15.rf,
                              fontWeight: FontWeight.w500,
                            ),
                            prefixIcon: Padding(
                              padding:
                                  EdgeInsets.only(left: 14.rw, right: 10.rw),
                              child: Icon(
                                Icons.search_rounded,
                                size: 20.ri,
                                color: AppTheme.textSecondary(isDark),
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 14.rh,
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 400.ms)
                          .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),

                      SizedBox(height: 16.rh),

                      // Sort Options
                      SizedBox(
                        height: 38.rh,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _buildSortChip(context, 'Recent',
                                Icons.access_time_rounded, isDark),
                            SizedBox(width: 8.rw),
                            _buildSortChip(context, 'A-Z',
                                Icons.sort_by_alpha_rounded, isDark),
                            SizedBox(width: 8.rw),
                            _buildSortChip(context, 'Number',
                                Icons.numbers_rounded, isDark),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                      SizedBox(height: 16.rh),
                    ],
                  ),
                ),
              ),

              // Favorites List
              BlocBuilder<HymnBloc, HymnState>(
                builder: (context, state) {
                  if (state is HymnLoading) {
                    return SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.accent(isDark),
                          strokeWidth: 3,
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
                    final favorites = state.favoriteDisplayHymns;

                    if (favorites.isEmpty) {
                      return SliverFillRemaining(
                        child: _buildEmptyState(context, isDark),
                      );
                    }

                    return SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 20.rw),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final hymn = favorites[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.rh),
                              child: SongCard(
                                hymn: hymn,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          HymnDetailScreen(hymn: hymn),
                                    ),
                                  );
                                },
                                onFavoriteTap: () {
                                  final newFavState = !hymn.isFavorite;
                                  context.read<HymnBloc>().add(
                                        ToggleFavorite(
                                          hymnId: hymn.id,
                                          isFavorite: newFavState,
                                        ),
                                      );
                                },
                              )
                                  .animate()
                                  .fadeIn(
                                    delay: (50 * index).ms,
                                    duration: 400.ms,
                                    curve: Curves.easeOut,
                                  )
                                  .slideY(
                                    begin: 0.1,
                                    end: 0,
                                    delay: (50 * index).ms,
                                    duration: 400.ms,
                                    curve: Curves.easeOut,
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
              ),

              SliverToBoxAdapter(child: SizedBox(height: 80.rh)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Heart
          Container(
            width: 120.w,
            height: 120.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.accent(isDark).withOpacity(0.2),
                  AppTheme.accent(isDark).withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.favorite_border_rounded,
              size: 60.sp,
              color: AppTheme.accent(isDark).withOpacity(0.7),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .scale(
                duration: 2000.ms,
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                curve: Curves.easeInOut,
              )
              .then()
              .scale(
                duration: 2000.ms,
                begin: const Offset(1.1, 1.1),
                end: const Offset(1, 1),
                curve: Curves.easeInOut,
              ),

          SizedBox(height: 32.h),

          Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary(isDark),
              letterSpacing: -0.5,
            ),
          ),

          SizedBox(height: 12.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 60.w),
            child: Text(
              'Tap the heart icon on any hymn to save it here for quick access',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textSecondary(isDark),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 32.h),

          // Explore Button
          GestureDetector(
            onTap: () {
              // Navigate to home (handled by navigation controller usually, but here we can just pop if pushed or switch tab)
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary(isDark),
                    AppTheme.primary(isDark).withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: AppTheme.primaryGlow(isDark, 0.3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.explore_rounded,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Explore Hymns',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ).animate().scale(delay: 400.ms, duration: 400.ms),
        ],
      ).animate().fadeIn(duration: 600.ms),
    );
  }

  Widget _buildErrorState(BuildContext context, String message, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: AppTheme.error(isDark).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 40.sp,
              color: AppTheme.error(isDark),
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'Unable to load favorites',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary(isDark),
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.w),
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textSecondary(isDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(
      BuildContext context, String label, IconData icon, bool isDark) {
    final isSelected = _sortBy == label;

    return GestureDetector(
      onTap: () => setState(() => _sortBy = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.rw, vertical: 8.rh),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppTheme.accent(isDark),
                    AppTheme.accent(isDark).withOpacity(0.8),
                  ],
                )
              : null,
          color: isSelected ? null : AppTheme.secondaryBg(isDark),
          borderRadius: BorderRadius.circular(10.rr),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppTheme.separator(isDark),
            width: 0.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.accent(isDark).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15.ri,
              color: isSelected ? Colors.white : AppTheme.textSecondary(isDark),
            ),
            SizedBox(width: 6.rw),
            Text(
              label,
              style: TextStyle(
                color:
                    isSelected ? Colors.white : AppTheme.textSecondary(isDark),
                fontSize: 13.rf,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
