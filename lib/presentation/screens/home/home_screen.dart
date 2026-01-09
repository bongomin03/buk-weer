// ✅ Migrated to new AppTheme system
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

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HymnBloc>().add(const WatchHymns());
    });
    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // -----------------------------------------------------------------
          // APP BAR
          // -----------------------------------------------------------------
          SliverAppBar(
            expandedHeight: 130.h,
            backgroundColor: AppTheme.background(isDark),
            elevation: 0,
            pinned: true,
            stretch: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              expandedTitleScale: 1.2,
              title: LayoutBuilder(
                builder: (context, constraints) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Library',
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: 22.sp,
                              color: AppTheme.textPrimary(isDark),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Discover hymns',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.sp,
                              color: AppTheme.textSecondary(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primary(isDark).withOpacity(0.03),
                      AppTheme.background(isDark),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 24.w),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showFilterOptions(context, isDark),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: AppTheme.surface(isDark),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: AppTheme.separator(isDark),
                          width: 0.5,
                        ),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: AppTheme.textPrimary(isDark),
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // -----------------------------------------------------------------
          // STICKY SEARCH BAR
          // -----------------------------------------------------------------
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickySearchBarDelegate(
              minHeight: 80.h,
              maxHeight: 80.h,
              isDark: isDark,
              child: _buildSearchBarContent(isDark),
            ),
          ),

          // -----------------------------------------------------------------
          // LIST CONTENT
          // -----------------------------------------------------------------
          BlocBuilder<HymnBloc, HymnState>(
            builder: (context, state) {
              if (state is HymnInitial || state is HymnLoading) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppTheme.primary(isDark),
                    ),
                  ),
                );
              }

              if (state is HymnError) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildErrorState(state.message, isDark),
                );
              }

              if (state is HymnLoaded) {
                final hymns = state.homeDisplayHymns;

                if (hymns.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(isDark),
                  );
                }

                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final hymn = hymns[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: SongCard(
                            showFavoriteButton: false,
                            showAuthor: false,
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
                              final user = FirebaseAuth.instance.currentUser;
                              if (user == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Please sign in to save favorites',
                                      style: textTheme.bodyMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppTheme.accent(isDark),
                                    action: SnackBarAction(
                                      label: 'Sign In',
                                      textColor: Colors.white,
                                      onPressed: () {
                                        Navigator.of(context)
                                            .popUntil((route) => route.isFirst);
                                      },
                                    ),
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
                              duration: 400.ms,
                              delay: (30 * index).ms,
                              curve: Curves.easeOut,
                            )
                            .slideY(
                              begin: 0.05,
                              end: 0,
                              delay: (30 * index).ms,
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
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBarContent(bool isDark) {
    final activeColor = AppTheme.primary(isDark);
    final iconColor =
        _isSearchFocused ? activeColor : AppTheme.textSecondary(isDark);
    final fillColor = AppTheme.surface(isDark);

    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
      child: AnimatedContainer(
        duration: 250.ms,
        curve: Curves.easeOutCubic,
        height: 52.h,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: _isSearchFocused
                ? activeColor.withOpacity(0.5)
                : AppTheme.separator(isDark),
            width: _isSearchFocused ? 2 : 0.5,
          ),
          boxShadow: _isSearchFocused
              ? AppTheme.primaryGlow(isDark, 0.3)
              : AppTheme.elevationLow(isDark),
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          style: Theme.of(context).textTheme.bodyLarge,
          cursorColor: activeColor,
          onChanged: (value) {
            context.read<HymnBloc>().add(SearchHymns(value));
            setState(() {});
          },
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.transparent,
            hintText: 'Search hymns...',
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textTertiary(isDark),
                ),
            prefixIcon: AnimatedSwitcher(
              duration: 300.ms,
              child: Icon(
                Icons.search_rounded,
                key: ValueKey(_isSearchFocused),
                color: iconColor,
                size: 22.sp,
              ),
            ),
            suffixIcon: AnimatedOpacity(
              opacity: _searchController.text.isNotEmpty ? 1.0 : 0.0,
              duration: 200.ms,
              child: InkWell(
                onTap: () {
                  _searchController.clear();
                  context.read<HymnBloc>().add(const SearchHymns(''));
                  setState(() {});
                  HapticFeedback.selectionClick();
                },
                child: Icon(
                  Icons.cancel_rounded,
                  color: AppTheme.textSecondary(isDark),
                  size: 20.sp,
                ),
              ),
            ),
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14.h),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(28.w),
            decoration: BoxDecoration(
              color: AppTheme.surface(isDark),
              shape: BoxShape.circle,
              boxShadow: AppTheme.elevationLow(isDark),
            ),
            child: Icon(
              Icons.library_music_rounded,
              size: 40.sp,
              color: AppTheme.textSecondary(isDark),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'No hymns found',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: 8.h),
          Text(
            'Try adjusting your search terms',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildErrorState(String message, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 48.sp,
            color: AppTheme.textSecondary(isDark),
          ),
          SizedBox(height: 16.h),
          Text(
            'Connection Error',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24.h),
          TextButton.icon(
            onPressed: () => context.read<HymnBloc>().add(const WatchHymns()),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primary(isDark),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _showFilterOptions(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.surface(isDark),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary(isDark).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Sort Library',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 24.h),
              _buildModernFilterOption(
                  Icons.numbers_rounded, 'By Number', 'Default order', isDark),
              _buildModernFilterOption(
                  Icons.sort_by_alpha_rounded, 'By Title', 'A-Z', isDark),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernFilterOption(
      IconData icon, String title, String subtitle, bool isDark) {
    return ListTile(
      onTap: () => Navigator.pop(context),
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: AppTheme.background(isDark),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: AppTheme.primary(isDark), size: 20.sp),
      ),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing:
          Icon(Icons.chevron_right, color: AppTheme.textSecondary(isDark)),
    );
  }
}

// -----------------------------------------------------------------------------
// STICKY HEADER DELEGATE
// -----------------------------------------------------------------------------
class _StickySearchBarDelegate extends SliverPersistentHeaderDelegate {
  _StickySearchBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
    required this.isDark,
  });
  final double minHeight;
  final double maxHeight;
  final Widget child;
  final bool isDark;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.background(isDark).withOpacity(0.85),
            border: Border(
              bottom: BorderSide(
                color: AppTheme.separator(isDark),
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
  double get maxExtent => maxHeight.roundToDouble();

  @override
  double get minExtent => minHeight.roundToDouble();

  @override
  bool shouldRebuild(_StickySearchBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child ||
        isDark != oldDelegate.isDark;
  }
}
