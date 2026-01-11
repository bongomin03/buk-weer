// 🎯 Premium Song Card - Refined Editorial Design
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  });

  final Hymn hymn;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final bool showFavoriteButton;

  @override
  State<SongCard> createState() => _SongCardState();
}

class _SongCardState extends State<SongCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Use specific surface colors for better contrast
    final cardColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () {
           HapticFeedback.lightImpact();
           widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()
            ..scale(_isPressed ? 0.98 : (_isHovered ? 1.01 : 1.0)),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            // Only show shadow when interacting (cleaner default state)
            boxShadow: (_isHovered || _isPressed) ? [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              )
            ] : [
               // Subtle definition shadow for default state
               BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.1 : 0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ],
            // Removed permanent border for a cleaner "surface" look
            border: isDark ? Border.all(color: Colors.white.withOpacity(0.05)) : null,
          ),
          child: Row(
            children: [
              // Premium Number Badge
              _buildNumberBadge(isDark),
              SizedBox(width: 16.w),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.hymn.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary(isDark),
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      widget.hymn.author.isNotEmpty ? widget.hymn.author : 'Traditional',
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'SF Pro Text',
                        fontSize: 13.sp,
                        color: AppTheme.textSecondary(isDark),
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),

              // Favorite Action
              if (widget.showFavoriteButton)
                IconButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    widget.onFavoriteTap?.call();
                  },
                  icon: Icon(
                    widget.hymn.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: widget.hymn.isFavorite 
                        ? AppTheme.accent(isDark) 
                        : AppTheme.textSecondary(isDark).withOpacity(0.3),
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberBadge(bool isDark) {
    return Container(
      width: 44.w,
      height: 44.w,
      decoration: BoxDecoration(
        // Soft filled background (Squircle)
        color: AppTheme.primary(isDark).withOpacity(isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        '${widget.hymn.number}',
        style: TextStyle(
          fontFamily: 'SF Pro Text', // Changed to sans-serif for numbers (cleaner)
          color: AppTheme.primary(isDark),
          fontWeight: FontWeight.w700,
          fontSize: 15.sp,
        ),
      ),
    );
  }
}