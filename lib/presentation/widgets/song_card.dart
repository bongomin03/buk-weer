// ✅ Migrated to new AppTheme system
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/hymn.dart';

class SongCard extends StatefulWidget {
  const SongCard({
    super.key,
    required this.hymn,
    required this.onTap,
    this.onFavoriteTap,
    this.showFavoriteButton = true,
    this.showAuthor = true,
  });

  final Hymn hymn;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final bool showFavoriteButton;
  final bool showAuthor;

  @override
  State<SongCard> createState() => _SongCardState();
}

class _SongCardState extends State<SongCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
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
              _buildNumberIndicator(isDark, textTheme),
              SizedBox(width: 16.w),

              // Hymn Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.hymn.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        height: 1.2,
                        color: AppTheme.textPrimary(isDark),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    if (widget.showAuthor) ...[
                      _buildMetaRow(
                        isDark: isDark,
                        textTheme: textTheme,
                        icon: Icons.person_outline_rounded,
                        text: widget.hymn.author.isEmpty
                            ? 'Traditional'
                            : widget.hymn.author,
                      ),
                    ] else ...[
                      _buildMetaRow(
                        isDark: isDark,
                        textTheme: textTheme,
                        icon: Icons.short_text_rounded,
                        text: (widget.hymn.subtitle?.isNotEmpty ?? false)
                            ? widget.hymn.subtitle!
                            : 'Hymn #${widget.hymn.number}',
                      ),
                    ]
                  ],
                ),
              ),

              // Favorite Action
              if (widget.showFavoriteButton) ...[
                SizedBox(width: 12.w),
                _buildFavoriteButton(isDark),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberIndicator(bool isDark, TextTheme textTheme) {
    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: AppTheme.primary(isDark).withOpacity(isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Center(
        child: Text(
          widget.hymn.number.toString(),
          style: textTheme.titleMedium?.copyWith(
            color: AppTheme.primary(isDark),
            fontWeight: FontWeight.w700,
            fontSize: 15.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow({
    required bool isDark,
    required TextTheme textTheme,
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14.sp,
          color: AppTheme.textSecondary(isDark),
        ),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            text,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
              color: AppTheme.textSecondary(isDark),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteButton(bool isDark) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onFavoriteTap?.call();
      },
      child: Container(
        padding: EdgeInsets.all(8.w),
        color: Colors.transparent,
        child: widget.hymn.isFavorite
            ? Icon(
                Icons.favorite_rounded,
                color: AppTheme.accent(isDark),
                size: 22.sp,
              )
                .animate()
                .scale(duration: 200.ms, curve: Curves.easeOutBack)
                .fadeIn()
            : Icon(
                Icons.favorite_border_rounded,
                color: AppTheme.textSecondary(isDark).withOpacity(0.5),
                size: 22.sp,
              ),
      ),
    );
  }
}
