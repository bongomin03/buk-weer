import 'dart:ui';

import 'package:buk_weer/presentation/screens/presentation/presentation_mode.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/performance_utils.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/hymn.dart';
import '../../blocs/hymn_bloc/hymn_bloc.dart';
import '../../blocs/hymn_bloc/hymn_event.dart';
import '../../blocs/hymn_bloc/hymn_state.dart';

class HymnDetailScreen extends StatefulWidget {
  const HymnDetailScreen({
    super.key,
    required this.hymn,
  });

  final Hymn hymn;

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  double _fontSize = 20;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background(isDark),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Subtle Top Gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200.h,
            child: RepaintBoundary(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primary(isDark).withOpacity(0.04),
                      AppTheme.background(isDark).withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          CustomScrollView(
            key: const Key('hymn_detail_scroll_view'),
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildModernAppBar(context, isDark),
              _buildHeroSection(context, isDark),
              _buildMetadataChips(context, isDark),
              _buildLyricsSliver(context, isDark),
            ],
          ),

          // Floating Control Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildModernFloatingBar(context, isDark),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────── MODERN APP BAR ─────────────────────────────────

  Widget _buildModernAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 0,
      toolbarHeight: 64.h,
      elevation: 0,
      backgroundColor: _isScrolled
          ? AppTheme.surface(isDark).withOpacity(0.92)
          : Colors.transparent,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle:
          isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: _buildGlassIconButton(
          context,
          isDark,
          Icons.arrow_back_ios_new_rounded,
          () => Navigator.pop(context),
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: _buildGlassIconButton(
            context,
            isDark,
            Icons.more_horiz_rounded,
            () => _showOptionsMenu(context, isDark),
          ),
        ),
      ],
      flexibleSpace: _isScrolled && PerformanceUtils.shouldEnableBlur(context)
          ? ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(color: Colors.transparent),
              ),
            )
          : null,
    );
  }

  Widget _buildGlassIconButton(
      BuildContext context, bool isDark, IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: AppTheme.surface(isDark).withOpacity(0.7),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppTheme.separator(isDark).withOpacity(0.3),
            width: 0.5,
          ),
        ),
        child: Icon(
          icon,
          size: 18.sp,
          color: AppTheme.textPrimary(isDark),
        ),
      ),
    );
  }

  // ────────────────────────────── HERO SECTION ──────────────────────────────────

  Widget _buildHeroSection(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;

    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 24.h),
        child: Column(
          children: [
            // Hymn number badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppTheme.primary(isDark).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: AppTheme.primary(isDark).withOpacity(0.3),
                  width: 0.5,
                ),
              ),
              child: Text(
                'NO. ${widget.hymn.number}',
                style: textTheme.labelMedium?.copyWith(
                  color: AppTheme.primary(isDark),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms, delay: 100.ms)
                .slideY(begin: 0.2, end: 0),

            SizedBox(height: 20.h),

            // Title
            Text(
              widget.hymn.title,
              textAlign: TextAlign.center,
              style: textTheme.displaySmall?.copyWith(
                fontFamily: 'Serif',
                height: 1.2,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms, delay: 200.ms)
                .slideY(begin: 0.2, end: 0),

            // Subtitle
            if (widget.hymn.subtitle?.isNotEmpty == true) ...[
              SizedBox(height: 12.h),
              Text(
                widget.hymn.subtitle!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppTheme.textSecondary(isDark),
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 300.ms),
            ],

            SizedBox(height: 20.h),

            // Author
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 16.sp,
                  color: AppTheme.textSecondary(isDark),
                ),
                SizedBox(width: 8.w),
                Text(
                  widget.hymn.author.isEmpty
                      ? 'Traditional'
                      : widget.hymn.author,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 500.ms, delay: 400.ms),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────── METADATA CHIPS ─────────────────────────────────

  Widget _buildMetadataChips(BuildContext context, bool isDark) {
    if ((widget.hymn.key?.isEmpty ?? true) &&
        (widget.hymn.timeSignature?.isEmpty ?? true) &&
        (widget.hymn.sdaRef?.isEmpty ?? true)) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            if (widget.hymn.key?.isNotEmpty == true)
              _buildMetaChip(context, isDark, Icons.music_note_rounded,
                  'Key: ${widget.hymn.key}'),
            if (widget.hymn.timeSignature?.isNotEmpty == true)
              _buildMetaChip(context, isDark, Icons.av_timer_rounded,
                  widget.hymn.timeSignature!),
            if (widget.hymn.sdaRef?.isNotEmpty == true)
              _buildMetaChip(context, isDark, Icons.book_rounded,
                  'SDA: #${widget.hymn.sdaRef}'),
          ],
        ),
      ).animate().fadeIn(duration: 500.ms, delay: 500.ms),
    );
  }

  Widget _buildMetaChip(
      BuildContext context, bool isDark, IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppTheme.surface(isDark),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppTheme.separator(isDark),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.sp,
            color: AppTheme.textSecondary(isDark),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────── LYRICS ──────────────────────────────────────

  Widget _buildLyricsSliver(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;

    // Calculate total item count:
    // - 1 for top spacing (SizedBox)
    // - 1 for Divider
    // - widget.hymn.lyrics.length for verses
    // - widget.hymn.lyrics.length for choruses (if chorus exists)
    // - 1 for bottom spacing
    final hasChorus = widget.hymn.chorus?.isNotEmpty == true;
    final itemsPerVerse = hasChorus ? 2 : 1; // verse + chorus (if exists)
    final totalItems = 2 + (widget.hymn.lyrics.length * itemsPerVerse) + 1;

    return SliverPadding(
      padding: EdgeInsets.only(bottom: 160.h),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            // Index 0: Top spacing
            if (index == 0) {
              return SizedBox(height: 32.h);
            }

            // Index 1: Divider
            if (index == 1) {
              return Column(
                children: [
                  Divider(
                      color: AppTheme.separator(isDark),
                      indent: 40,
                      endIndent: 40),
                  SizedBox(height: 40.h),
                ],
              );
            }

            // Calculate verse index and whether this is a chorus
            final itemIndex = index - 2;
            final verseIndex = itemIndex ~/ itemsPerVerse;
            final isChorusItem = hasChorus && (itemIndex % itemsPerVerse == 1);

            // Last item: Bottom spacing
            if (verseIndex >= widget.hymn.lyrics.length) {
              return SizedBox(height: 20.h);
            }

            // Build chorus
            if (isChorusItem) {
              final chorusLines = widget.hymn.chorus!.split('\n');

              return RepaintBoundary(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 32.h, left: 16.w),
                        padding:
                            EdgeInsets.only(left: 20.w, top: 8.h, bottom: 8.h),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: AppTheme.accent(isDark).withOpacity(0.6),
                              width: 3,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Text(
                                'CHORUS',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppTheme.accent(isDark),
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ...chorusLines.map((line) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: Text(
                                  line,
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontSize: Responsive.fontSize(_fontSize),
                                    height: 1.6,
                                    fontFamily: 'Serif',
                                    fontStyle: FontStyle.italic,
                                    color: AppTheme.textPrimary(isDark)
                                        .withOpacity(0.9),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: -0.05, end: 0),
                    ),
                  ),
                ),
              );
            }

            // Build verse
            final verseLines = widget.hymn.lyrics[verseIndex].split('\n');

            return RepaintBoundary(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 32.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Verse number
                          Container(
                            width: 28.w,
                            height: 28.w,
                            margin: EdgeInsets.only(right: 16.w, top: 6.h),
                            decoration: BoxDecoration(
                              color: AppTheme.primary(isDark).withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${verseIndex + 1}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppTheme.primary(isDark),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          // Verse content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: verseLines.map((line) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: Text(
                                    line,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontSize: Responsive.fontSize(_fontSize),
                                      height: 1.6,
                                      fontFamily: 'Serif',
                                      color: AppTheme.textPrimary(isDark),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: -0.05, end: 0),
                  ),
                ),
              ),
            );
          },
          childCount: totalItems,
        ),
      ),
    );
  }

  // ───────────────────────────── MODERN FLOATING BAR ────────────────────────────

  Widget _buildModernFloatingBar(BuildContext context, bool isDark) {
    return RepaintBoundary(
      child: BlocBuilder<HymnBloc, HymnState>(
        builder: (context, state) {
          bool isFavorite = widget.hymn.isFavorite;
          if (state is HymnLoaded) {
            final hymnInState = state.hymns.firstWhere(
              (h) => h.id == widget.hymn.id,
              orElse: () => widget.hymn,
            );
            isFavorite = hymnInState.isFavorite;
          }

          return Container(
            padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 40.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.background(isDark).withOpacity(0),
                  AppTheme.background(isDark).withOpacity(0.95),
                  AppTheme.background(isDark),
                ],
                stops: const [0, 0.4, 1],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    // 1. Blur Layer (Conditional) - MUST BE FIRST (behind content)
                    if (PerformanceUtils.shouldEnableBlur(context))
                      ClipRRect(
                        borderRadius: BorderRadius.circular(40.r),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(color: Colors.transparent),
                        ),
                      ),

                    // 2. Content Layer - MUST BE LAST (receives touch events)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(40.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: PerformanceUtils.shouldEnableBlur(context)
                              ? AppTheme.surface(isDark).withOpacity(0.85)
                              : PerformanceUtils.alternateGlassColor(
                                  context, isDark),
                          borderRadius: BorderRadius.circular(40.r),
                          border: Border.all(
                            color: AppTheme.separator(isDark).withOpacity(0.5),
                            width: 0.5,
                          ),
                          boxShadow: AppTheme.elevationMedium(isDark),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _modernControlButton(
                              context,
                              isDark,
                              icon: isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              label: 'Save',
                              active: isFavorite,
                              activeColor: AppTheme.accent(isDark),
                              onTap: () => _handleFavoriteTap(
                                  context, isFavorite, isDark),
                            ),
                            _verticalDivider(isDark),
                            _modernControlButton(
                              context,
                              isDark,
                              icon: Icons.text_fields_rounded,
                              label: 'Size',
                              onTap: () =>
                                  _showModernTextSizeDialog(context, isDark),
                            ),
                            _verticalDivider(isDark),
                            _modernControlButton(
                              context,
                              isDark,
                              icon: Icons.ios_share_rounded,
                              label: 'Share',
                              onTap: () => _showShareSheet(context),
                            ),
                            _verticalDivider(isDark),
                            _modernControlButton(
                              context,
                              isDark,
                              icon: Icons.play_circle_rounded,
                              label: 'Present',
                              isPrimary: true,
                              activeColor: AppTheme.primary(isDark),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PresentationModeScreen(
                                        hymn: widget.hymn),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().slideY(
              begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
        },
      ),
    );
  }

  void _handleFavoriteTap(BuildContext context, bool isFavorite, bool isDark) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sign in to save favorites',
              style: TextStyle(color: Colors.white)),
          backgroundColor: AppTheme.accent(isDark),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    context
        .read<HymnBloc>()
        .add(ToggleFavorite(hymnId: widget.hymn.id, isFavorite: !isFavorite));
  }

  Widget _verticalDivider(bool isDark) {
    return Container(
      width: 0.5,
      height: 20.h,
      color: AppTheme.separator(isDark).withOpacity(0.5),
    );
  }

  Widget _modernControlButton(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
    bool isPrimary = false,
    Color? activeColor,
  }) {
    final effectiveColor = active || isPrimary
        ? (activeColor ?? AppTheme.primary(isDark))
        : AppTheme.textSecondary(isDark);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22.sp, color: effectiveColor),
              SizedBox(height: 4.h),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10.sp,
                      color: effectiveColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────── MODERN DIALOGS ──────────────────────────────────

  void _showOptionsMenu(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary(isDark).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                children: [
                  _modernMenuItem(context, isDark, Icons.download_rounded,
                      'Download', 'Save for offline'),
                  SizedBox(height: 12.h),
                  _modernMenuItem(context, isDark, Icons.playlist_add_rounded,
                      'Add to Playlist', 'Organize favorites'),
                  SizedBox(height: 12.h),
                  _modernMenuItem(context, isDark, Icons.info_outline_rounded,
                      'Details', 'View history'),
                ],
              ),
            ),
          ],
        );

        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: PerformanceUtils.shouldEnableBlur(context)
              ? BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface(isDark).withOpacity(0.95),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24.r)),
                    ),
                    child: content,
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface(isDark),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24.r)),
                  ),
                  child: content,
                ),
        );
      },
    );
  }

  Widget _modernMenuItem(BuildContext context, bool isDark, IconData icon,
      String title, String subtitle) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.background(isDark),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppTheme.separator(isDark),
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppTheme.primary(isDark).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: AppTheme.primary(isDark), size: 20.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showModernTextSizeDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) {
        final dialogContent = Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Text Size',
                  style: Theme.of(context).textTheme.headlineSmall),
              SizedBox(height: 20.h),
              _modernTextSizeOption(context, isDark, 'Small', 16),
              SizedBox(height: 8.h),
              _modernTextSizeOption(context, isDark, 'Medium', 20),
              SizedBox(height: 8.h),
              _modernTextSizeOption(context, isDark, 'Large', 24),
              SizedBox(height: 8.h),
              _modernTextSizeOption(context, isDark, 'Extra Large', 28),
            ],
          ),
        );

        final dialog = Dialog(
          backgroundColor: PerformanceUtils.shouldEnableBlur(context)
              ? AppTheme.surface(isDark).withOpacity(0.95)
              : AppTheme.surface(isDark),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
          child: dialogContent,
        );

        return PerformanceUtils.shouldEnableBlur(context)
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: dialog,
              )
            : dialog;
      },
    );
  }

  Widget _modernTextSizeOption(
      BuildContext context, bool isDark, String label, double size) {
    final selected = _fontSize == size;
    final activeColor = AppTheme.primary(isDark);

    return InkWell(
      onTap: () {
        setState(() => _fontSize = size);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: selected ? activeColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected ? activeColor : AppTheme.separator(isDark),
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.text_fields,
                size: (14 + (size - 16) * 0.5).sp,
                color: selected ? activeColor : AppTheme.textSecondary(isDark)),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color:
                          selected ? activeColor : AppTheme.textPrimary(isDark),
                    ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, color: activeColor, size: 18.sp),
          ],
        ),
      ),
    );
  }

  void _showShareSheet(BuildContext context) {
    final StringBuffer shareText = StringBuffer()
      ..writeln('${widget.hymn.number} - ${widget.hymn.title}');

    if (widget.hymn.subtitle?.isNotEmpty == true) {
      shareText.writeln('\nSubtitle: ${widget.hymn.subtitle}');
    }
    if (widget.hymn.author.isNotEmpty == true) {
      shareText.writeln('\nAuthor: ${widget.hymn.author}');
    }

    for (int i = 0; i < widget.hymn.lyrics.length; i++) {
      shareText.writeln('\nVerse ${i + 1}:\n${widget.hymn.lyrics[i]}');
    }
    if (widget.hymn.chorus?.isNotEmpty == true) {
      shareText.writeln('\nChorus:\n${widget.hymn.chorus}');
    }

    final shareContent = shareText.toString();
    Share.share(shareContent);
  }
}
