// ✅ Migrated to new AppTheme system
import 'package:buk_weer/presentation/screens/admin/add_edit_hymn.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/hymn.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  Stream<List<Hymn>>? _hymnsStream;
  List<Hymn> _filteredHymns = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadHymns();
  }

  void _loadHymns() {
    setState(() {
      _hymnsStream = DependencyInjection.hymnRepository.getHymns();
    });
  }

  void _updateSearch(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
          child: StreamBuilder<List<Hymn>>(
              stream: _hymnsStream,
              builder: (context, snapshot) {
                final allHymns = snapshot.data ?? [];
                final totalHymns = allHymns.length;

                final categories =
                    allHymns.map((e) => e.category).toSet().toList();
                final totalCategories = categories.length;

                _filteredHymns = allHymns.where((hymn) {
                  final query = _searchQuery.toLowerCase();
                  return hymn.title.toLowerCase().contains(query) ||
                      hymn.number.toString().contains(query) ||
                      hymn.author.toLowerCase().contains(query);
                }).toList();

                _filteredHymns.sort((a, b) => a.number.compareTo(b.number));

                return Column(
                  children: [
                    _buildHeader(context, isDark, totalHymns, totalCategories),
                    _buildTabBar(context, isDark),
                    SizedBox(height: 16.h),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAllHymnsTab(
                              context,
                              isDark,
                              snapshot.connectionState ==
                                  ConnectionState.waiting),
                          _buildCategoriesTab(
                              context, isDark, allHymns, categories),
                          _buildAnalyticsTab(context, isDark, allHymns),
                        ],
                      ),
                    ),
                  ],
                );
              }),
        ),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditHymnScreen(),
            ),
          );
          _loadHymns();
        },
        backgroundColor: AppTheme.primary(isDark),
        foregroundColor: Colors.white,
        elevation: 0,
        icon: Icon(Icons.add_rounded, size: 24.sp),
        label: Text(
          'Add Hymn',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ).animate().scale(delay: 400.ms, duration: 400.ms),
    );
  }

  Widget _buildHeader(
      BuildContext context, bool isDark, int totalHymns, int totalCategories) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accent(isDark),
                      AppTheme.accent(isDark).withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accent(isDark).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin Panel',
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary(isDark),
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Manage hymnal content',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.textSecondary(isDark).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface(isDark).withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppTheme.textPrimary(isDark),
                    size: 24.sp,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  isDark,
                  icon: Icons.library_music_rounded,
                  label: 'Total Hymns',
                  value: totalHymns.toString(),
                  color: AppTheme.primary(isDark),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildStatCard(
                  context,
                  isDark,
                  icon: Icons.category_rounded,
                  label: 'Categories',
                  value: totalCategories.toString(),
                  color: AppTheme.tertiary(isDark),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(BuildContext context, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: AppTheme.secondaryBg(isDark),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppTheme.separator(isDark),
          width: 0.5,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primary(isDark),
              AppTheme.primary(isDark).withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary(isDark),
        labelStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        padding: EdgeInsets.all(4.w),
        tabs: const [
          Tab(text: 'All Hymns'),
          Tab(text: 'Categories'),
          Tab(text: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: color, size: 18.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary(isDark),
              letterSpacing: -0.5,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.textSecondary(isDark).withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllHymnsTab(BuildContext context, bool isDark, bool isLoading) {
    if (isLoading) {
      return Center(
          child: CircularProgressIndicator(color: AppTheme.primary(isDark)));
    }

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.secondaryBg(isDark),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppTheme.separator(isDark),
                width: 0.5,
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _updateSearch,
              style: TextStyle(
                color: AppTheme.textPrimary(isDark),
                fontSize: 15.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Search hymns...',
                hintStyle: TextStyle(
                  color: AppTheme.textTertiary(isDark),
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppTheme.textSecondary(isDark),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear,
                            size: 18, color: AppTheme.textSecondary(isDark)),
                        onPressed: () {
                          _searchController.clear();
                          _updateSearch('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: 16.h),

        // Hymns List
        Expanded(
          child: _filteredHymns.isEmpty
              ? Center(
                  child: Text(
                  'No hymns found',
                  style: TextStyle(color: AppTheme.textSecondary(isDark)),
                ))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  itemCount: _filteredHymns.length,
                  itemBuilder: (context, index) {
                    final hymn = _filteredHymns[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: _buildHymnListItem(context, isDark, hymn),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHymnListItem(BuildContext context, bool isDark, Hymn hymn) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppTheme.separator(isDark),
          width: 0.5,
        ),
        boxShadow: AppTheme.elevationLow(isDark),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary(isDark).withOpacity(0.2),
                  AppTheme.primary(isDark).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                hymn.number.toString(),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary(isDark),
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hymn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary(isDark),
                  ),
                ),
                Text(
                  '${hymn.author.isNotEmpty ? hymn.author : "Unknown"} • ${hymn.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.edit_rounded,
                  color: AppTheme.primary(isDark),
                  size: 20.sp,
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddEditHymnScreen(hymn: hymn),
                    ),
                  );
                  _loadHymns();
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_rounded,
                  color: AppTheme.error(isDark),
                  size: 20.sp,
                ),
                onPressed: () => _showDeleteConfirmation(context, isDark, hymn),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(BuildContext context, bool isDark,
      List<Hymn> allHymns, List<String> categories) {
    if (categories.isEmpty) {
      return Center(
          child: Text('No categories yet',
              style: TextStyle(color: AppTheme.textSecondary(isDark))));
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final count = allHymns.where((h) => h.category == category).length;

        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: _buildCategoryCard(context, isDark, category, count),
        ).animate().fadeIn(
              delay: (50 * index).ms,
              duration: 400.ms,
            );
      },
    );
  }

  Widget _buildCategoryCard(
      BuildContext context, bool isDark, String category, int count) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppTheme.separator(isDark),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary(isDark).withOpacity(0.2),
                  AppTheme.primary(isDark).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.folder_rounded,
              color: AppTheme.primary(isDark),
              size: 24.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary(isDark),
                  ),
                ),
                Text(
                  '$count hymns',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(
      BuildContext context, bool isDark, List<Hymn> allHymns) {
    final totalLyrics =
        allHymns.fold<int>(0, (prev, element) => prev + element.lyrics.length);
    final favCount = allHymns.where((h) => h.isFavorite).length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatCard(context, isDark,
              icon: Icons.favorite_rounded,
              label: 'Total Favorites',
              value: favCount.toString(),
              color: AppTheme.accent(isDark)),
          SizedBox(height: 12.h),
          _buildStatCard(context, isDark,
              icon: Icons.format_quote_rounded,
              label: 'Total Verses',
              value: totalLyrics.toString(),
              color: AppTheme.accentAlt(isDark)),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  void _showDeleteConfirmation(BuildContext context, bool isDark, Hymn hymn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface(isDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Text(
          'Delete Hymn?',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary(isDark),
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${hymn.title}"? This action cannot be undone.',
          style: TextStyle(
            fontSize: 15.sp,
            color: AppTheme.textSecondary(isDark),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppTheme.textSecondary(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              // Perform delete
              await DependencyInjection.hymnRepository.deleteHymn(hymn.id);
              if (mounted) {
                Navigator.pop(context); // Close dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: const Text('Hymn deleted successfully'),
                      backgroundColor: AppTheme.error(isDark)),
                );
                // Refresh list
                _loadHymns();
              }
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: AppTheme.error(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
