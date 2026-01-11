// 🎯 Premium Hymn Detail - Immersive Reading Experience
import 'dart:ui';
import 'package:buk_weer/presentation/screens/presentation/presentation_mode.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/performance_utils.dart';
import '../../../domain/entities/hymn.dart';
import '../../blocs/hymn_bloc/hymn_bloc.dart';
import '../../blocs/hymn_bloc/hymn_event.dart';
import '../../blocs/hymn_bloc/hymn_state.dart';

class HymnDetailScreen extends StatefulWidget {
  const HymnDetailScreen({super.key, required this.hymn});
  final Hymn hymn;

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> with TickerProviderStateMixin {
  double _fontSize = 20;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;
  late AnimationController _fadeController;
  late AnimationController _heroController;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  void _onScroll() {
    if (_scrollController.offset > 50 && !_isScrolled) {
      setState(() => _isScrolled = true);
    } else if (_scrollController.offset <= 50 && _isScrolled) {
      setState(() => _isScrolled = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  bool get _isLargeScreen => MediaQuery.of(context).size.width > 700;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Premium reading background
    final backgroundColor = isDark 
        ? const Color(0xFF0F0F0F)
        : const Color(0xFFFAF8F5);
    
    final pageColor = isDark
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFFFFFFE);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        extendBodyBehindAppBar: true,
        body: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Atmospheric background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [
                      AppTheme.primary(isDark).withOpacity(isDark ? 0.03 : 0.02),
                      backgroundColor,
                    ],
                    stops: const [0.0, 0.5],
                  ),
                ),
              ),
            ),

            // Main reading content
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 720),
                decoration: _isLargeScreen
                    ? BoxDecoration(
                        color: pageColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                            blurRadius: 40,
                            offset: const Offset(0, 10),
                            spreadRadius: -5,
                          ),
                        ],
                      )
                    : BoxDecoration(color: pageColor),
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    _buildNavigationBar(context, isDark),
                    _buildHeroHeader(context, isDark),
                    _buildMetadataSection(context, isDark),
                    _buildLyricsSection(context, isDark),
                    SliverToBoxAdapter(child: SizedBox(height: _isLargeScreen ? 140 : 120.h)),
                  ],
                ),
              ),
            ),

            // Floating action bar
            Positioned(
              left: 0,
              right: 0,
              bottom: _isLargeScreen ? 40 : 32,
              child: Center(
                child: _buildFloatingActions(context, isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Premium Navigation Bar
  Widget _buildNavigationBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      pinned: true,
      floating: false,
      elevation: 0,
      toolbarHeight: _isLargeScreen ? 72 : 64,
      backgroundColor: _isScrolled
          ? (isDark ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFE))
              .withOpacity(0.95)
          : Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: isDark 
          ? SystemUiOverlayStyle.light 
          : SystemUiOverlayStyle.dark,
      
      leadingWidth: _isLargeScreen ? 72 : 64,
      leading: Padding(
        padding: EdgeInsets.only(left: _isLargeScreen ? 24 : 20.w),
        child: Center(
          child: _buildNavButton(
            context,
            isDark,
            Icons.arrow_back_rounded,
            () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
      ),
      
      actions: [
        Padding(
          padding: EdgeInsets.only(right: _isLargeScreen ? 24 : 20.w),
          child: _buildNavButton(
            context,
            isDark,
            Icons.more_horiz_rounded,
            () => _showOptionsMenu(context, isDark),
          ),
        ),
      ],
      
      flexibleSpace: _isScrolled
          ? ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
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
            )
          : null,
    );
  }

  // Refined nav button
  Widget _buildNavButton(
    BuildContext context,
    bool isDark,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _isScrolled 
                ? Colors.transparent
                : (isDark 
                    ? const Color(0xFF2A2A2A).withOpacity(0.6)
                    : Colors.white.withOpacity(0.8)),
            border: Border.all(
              color: AppTheme.separator(isDark).withOpacity(_isScrolled ? 0 : 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: AppTheme.textPrimary(isDark),
          ),
        ),
      ),
    );
  }

  // Hero Header Section
  Widget _buildHeroHeader(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _isLargeScreen ? 48 : 32.w,
          _isLargeScreen ? 80 : 60.h,
          _isLargeScreen ? 48 : 32.w,
          _isLargeScreen ? 32 : 24.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Number badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.primary(isDark).withOpacity(0.25),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'NO. ${widget.hymn.number}',
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 12 : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary(isDark),
                  letterSpacing: 1.5,
                ),
              ),
            ).animate(onPlay: (controller) => controller.forward())
              .fadeIn(duration: 500.ms, delay: 200.ms)
              .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
            
            SizedBox(height: _isLargeScreen ? 24 : 20.h),
            
            // Title
            Text(
              widget.hymn.title,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: _isLargeScreen ? 36 : 30.sp,
                fontWeight: FontWeight.w400,
                height: 1.2,
                color: AppTheme.textPrimary(isDark),
                letterSpacing: -1,
              ),
            ).animate(onPlay: (controller) => controller.forward())
              .fadeIn(duration: 600.ms, delay: 300.ms)
              .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
            
            if (widget.hymn.subtitle?.isNotEmpty ?? false) ...[
              SizedBox(height: _isLargeScreen ? 16 : 14.h),
              Text(
                widget.hymn.subtitle!,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: _isLargeScreen ? 20 : 18.sp,
                  fontWeight: FontWeight.w300,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                  color: AppTheme.textSecondary(isDark),
                  letterSpacing: -0.3,
                ),
              ).animate(onPlay: (controller) => controller.forward())
                .fadeIn(duration: 600.ms, delay: 400.ms)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),
            ],
          ],
        ),
      ),
    );
  }

  // Metadata chips section
  Widget _buildMetadataSection(BuildContext context, bool isDark) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 48 : 32.w,
          vertical: _isLargeScreen ? 16 : 12.h,
        ),
        child: Wrap(
          spacing: _isLargeScreen ? 12 : 10.w,
          runSpacing: _isLargeScreen ? 12 : 10.h,
          children: [
            if (widget.hymn.author.isNotEmpty)
              _buildMetaChip(
                isDark,
                Icons.person_outline_rounded,
                widget.hymn.author,
              ),
            if (widget.hymn.category.isNotEmpty)
              _buildMetaChip(
                isDark,
                Icons.label_outline_rounded,
                widget.hymn.category,
              ),
            if (widget.hymn.author.isNotEmpty)
              _buildMetaChip(
                isDark,
                Icons.music_note_outlined,
                widget.hymn.author,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip(bool isDark, IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _isLargeScreen ? 14 : 12.w,
        vertical: _isLargeScreen ? 8 : 7.h,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark).withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.separator(isDark).withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: _isLargeScreen ? 16 : 14.sp,
            color: AppTheme.textSecondary(isDark),
          ),
          SizedBox(width: _isLargeScreen ? 7 : 6.w),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: _isLargeScreen ? 14 : 13.sp,
              color: AppTheme.textSecondary(isDark),
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }

  // Premium Lyrics Section
  Widget _buildLyricsSection(BuildContext context, bool isDark) {
    // Build combined list of verses and chorus
    final List<Map<String, dynamic>> sections = [];
    final verses = widget.hymn.lyrics;
    final chorus = widget.hymn.chorus;

    // If there's a separate chorus field, interleave it with verses
    if (chorus != null && chorus.isNotEmpty) {
      for (int i = 0; i < verses.length; i++) {
        // Add verse
        sections.add({
          'content': verses[i],
          'isChorus': false,
          'verseNumber': i + 1,
        });
        // Add chorus after each verse (except the last one, to avoid repetition at the end)
        if (i < verses.length - 1) {
          sections.add({
            'content': chorus,
            'isChorus': true,
          });
        }
      }
    } else {
      // No separate chorus field, just use verses (some might start with "Chorus:")
      for (int i = 0; i < verses.length; i++) {
        final verse = verses[i];
        final isChorus = verse.toLowerCase().startsWith('chorus');
        sections.add({
          'content': verse,
          'isChorus': isChorus,
          'verseNumber': isChorus ? null : i + 1,
        });
      }
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: _isLargeScreen ? 48 : 32.w,
        vertical: _isLargeScreen ? 32 : 24.h,
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index >= sections.length) return null;

            final section = sections[index];
            final content = section['content'] as String;
            final isChorus = section['isChorus'] as bool;
            final verseNumber = section['verseNumber'] as int?;

            // Clean chorus text if it starts with "Chorus:"
            final displayContent = isChorus && content.toLowerCase().startsWith('chorus')
                ? content.replaceFirst(RegExp(r'chorus:?\s*', caseSensitive: false), '')
                : content;

            return Padding(
              padding: EdgeInsets.only(
                bottom: _isLargeScreen ? 32 : 28.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verse label
                  if (!isChorus && sections.length > 1 && verseNumber != null) ...[
                    Text(
                      'Verse $verseNumber',
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: _isLargeScreen ? 12 : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textTertiary(isDark),
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: _isLargeScreen ? 12 : 10.h),
                  ],

                  // Chorus label
                  if (isChorus) ...[
                    Text(
                      'Chorus',
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: _isLargeScreen ? 12 : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary(isDark),
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: _isLargeScreen ? 12 : 10.h),
                  ],

                  // Verse/Chorus text
                  Container(
                    padding: EdgeInsets.all(_isLargeScreen ? 24 : 20.w),
                    decoration: BoxDecoration(
                      color: isChorus
                          ? AppTheme.primary(isDark).withOpacity(0.03)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 14.r),
                      border: isChorus
                          ? Border.all(
                              color: AppTheme.primary(isDark).withOpacity(0.15),
                              width: 1,
                            )
                          : null,
                    ),
                    child: Text(
                      displayContent,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: _fontSize,
                        fontWeight: isChorus ? FontWeight.w500 : FontWeight.w400,
                        height: 1.8,
                        color: AppTheme.textPrimary(isDark),
                        letterSpacing: -0.2,
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ),
                ],
              ),
            );
          },
          childCount: sections.length,
        ),
      ),
    );
  }

  // Floating Action Bar
  Widget _buildFloatingActions(BuildContext context, bool isDark) {
    return BlocBuilder<HymnBloc, HymnState>(
      builder: (context, state) {
        final isFavorite = state is HymnLoaded
            ? state.hymns.firstWhere(
                (h) => h.id == widget.hymn.id,
                orElse: () => widget.hymn,
              ).isFavorite
            : widget.hymn.isFavorite;

        return Container(
          constraints: BoxConstraints(
            maxWidth: _isLargeScreen ? 500 : MediaQuery.of(context).size.width - 48,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: _isLargeScreen ? 20 : 16.w,
            vertical: _isLargeScreen ? 16 : 14.h,
          ),
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF1C1C1C) : Colors.white)
                .withOpacity(0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppTheme.separator(isDark).withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
                blurRadius: 24,
                offset: const Offset(0, 8),
                spreadRadius: -4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    isDark,
                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    isFavorite ? 'Saved' : 'Save',
                    () => _handleFavoriteTap(context, isFavorite, isDark),
                    isActive: isFavorite,
                  ),
                  _divider(isDark),
                  _buildActionButton(
                    isDark,
                    Icons.text_fields_rounded,
                    'Size',
                    () => _showTextSizeDialog(context, isDark),
                  ),
                  _divider(isDark),
                  _buildActionButton(
                    isDark,
                    Icons.share_outlined,
                    'Share',
                    () => _showShareSheet(context),
                  ),
                  _divider(isDark),
                  _buildActionButton(
                    isDark,
                    Icons.present_to_all_rounded,
                    'Present',
                    () {
                      HapticFeedback.mediumImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PresentationMode(hymn: widget.hymn),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(
    bool isDark,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isActive = false,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: _isLargeScreen ? 10 : 8.h,
              horizontal: _isLargeScreen ? 8 : 4.w,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: _isLargeScreen ? 22 : 20.sp,
                  color: isActive
                      ? AppTheme.accent(isDark)
                      : AppTheme.textPrimary(isDark),
                ),
                SizedBox(height: _isLargeScreen ? 6 : 5.h),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: _isLargeScreen ? 12 : 11.sp,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive
                        ? AppTheme.accent(isDark)
                        : AppTheme.textSecondary(isDark),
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

  Widget _divider(bool isDark) => Container(
    height: _isLargeScreen ? 48 : 44.h,
    width: 1,
    color: AppTheme.separator(isDark).withOpacity(0.3),
  );

  void _handleFavoriteTap(BuildContext context, bool isFavorite, bool isDark) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sign in to save favorites',
            style: TextStyle(
              fontFamily: 'SF Pro Text',
              color: isDark ? Colors.white : Colors.white,
            ),
          ),
          backgroundColor: AppTheme.surface(isDark),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.all(_isLargeScreen ? 24 : 20.w),
        ),
      );
      return;
    }
    context.read<HymnBloc>().add(
      ToggleFavorite(hymnId: widget.hymn.id, isFavorite: !isFavorite),
    );
  }

  // Premium Options Menu
  void _showOptionsMenu(BuildContext context, bool isDark) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surface(isDark),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            _isLargeScreen ? 32 : 24.w,
            _isLargeScreen ? 24 : 20.h,
            _isLargeScreen ? 32 : 24.w,
            _isLargeScreen ? 32 : 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.separator(isDark),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: _isLargeScreen ? 28 : 24.h),
              
              // Title
              Text(
                'Options',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: _isLargeScreen ? 24 : 22.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary(isDark),
                ),
              ),
              SizedBox(height: _isLargeScreen ? 24 : 20.h),
              
              // Menu items
              _buildMenuItem(
                context,
                isDark,
                Icons.download_outlined,
                'Download',
                'Save for offline access',
              ),
              SizedBox(height: _isLargeScreen ? 14 : 12.h),
              _buildMenuItem(
                context,
                isDark,
                Icons.playlist_add_rounded,
                'Add to Playlist',
                'Create or add to collection',
              ),
              SizedBox(height: _isLargeScreen ? 14 : 12.h),
              _buildMenuItem(
                context,
                isDark,
                Icons.info_outline_rounded,
                'Hymn Details',
                'View history and information',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    bool isDark,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 14.r),
        child: Container(
          padding: EdgeInsets.all(_isLargeScreen ? 18 : 16.w),
          decoration: BoxDecoration(
            color: AppTheme.background(isDark),
            borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 14.r),
            border: Border.all(
              color: AppTheme.separator(isDark).withOpacity(0.4),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(_isLargeScreen ? 12 : 10.w),
                decoration: BoxDecoration(
                  color: AppTheme.primary(isDark).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(_isLargeScreen ? 12 : 10.r),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primary(isDark),
                  size: _isLargeScreen ? 22 : 20.sp,
                ),
              ),
              SizedBox(width: _isLargeScreen ? 16 : 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: _isLargeScreen ? 16 : 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary(isDark),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: _isLargeScreen ? 14 : 13.sp,
                        color: AppTheme.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Premium Text Size Dialog
  void _showTextSizeDialog(BuildContext context, bool isDark) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (_) {
        return Dialog(
          backgroundColor: AppTheme.surface(isDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_isLargeScreen ? 24 : 20.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(_isLargeScreen ? 28 : 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading Size',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: _isLargeScreen ? 24 : 22.sp,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary(isDark),
                  ),
                ),
                SizedBox(height: _isLargeScreen ? 24 : 20.h),
                _buildTextSizeOption(context, isDark, 'Small', 16),
                SizedBox(height: _isLargeScreen ? 10 : 8.h),
                _buildTextSizeOption(context, isDark, 'Regular', 20),
                SizedBox(height: _isLargeScreen ? 10 : 8.h),
                _buildTextSizeOption(context, isDark, 'Large', 24),
                SizedBox(height: _isLargeScreen ? 10 : 8.h),
                _buildTextSizeOption(context, isDark, 'Extra Large', 28),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextSizeOption(
    BuildContext context,
    bool isDark,
    String label,
    double size,
  ) {
    final isSelected = _fontSize == size;
    
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _fontSize = size);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: _isLargeScreen ? 16 : 14.w,
          vertical: _isLargeScreen ? 14 : 12.h,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary(isDark).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12.r),
          border: Border.all(
            color: isSelected
                ? AppTheme.primary(isDark)
                : AppTheme.separator(isDark).withOpacity(0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.text_fields_rounded,
              size: (16 + (size - 16) * 0.3).sp,
              color: isSelected
                  ? AppTheme.primary(isDark)
                  : AppTheme.textSecondary(isDark),
            ),
            SizedBox(width: _isLargeScreen ? 14 : 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  fontSize: _isLargeScreen ? 16 : 15.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? AppTheme.primary(isDark)
                      : AppTheme.textPrimary(isDark),
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: AppTheme.primary(isDark),
                size: _isLargeScreen ? 22 : 20.sp,
              ),
          ],
        ),
      ),
    );
  }

  void _showShareSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    Share.share(
      '🎵 ${widget.hymn.title}\n\nHymn #${widget.hymn.number}\n\nShared from Buk Weer',
    );
  }
}