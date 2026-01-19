// ✅ Migrated to new AppTheme system
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/hymn.dart';

class PresentationModeScreen extends StatefulWidget {
  const PresentationModeScreen({super.key, required this.hymn});
  final Hymn hymn;

  @override
  State<PresentationModeScreen> createState() => _PresentationModeScreenState();
}

class _PresentationModeScreenState extends State<PresentationModeScreen> {
  final PageController _pageController = PageController();
  final List<Map<String, dynamic>> _slides = [];
  Timer? _controlsTimer;

  bool _showControls = false;
  int _currentSlide = 0;

  @override
  void initState() {
    super.initState();
    // Force immersive mode with dark system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ));
    _buildSlides();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));
    _pageController.dispose();
    _controlsTimer?.cancel();
    super.dispose();
  }

  void _buildSlides() {
    _slides.add({'type': 'title'});

    for (int i = 0; i < widget.hymn.lyrics.length; i++) {
      _slides.add({
        'type': 'verse',
        'content': widget.hymn.lyrics[i],
        'index': i + 1,
      });

      if (widget.hymn.chorus?.isNotEmpty == true) {
        _slides.add({
          'type': 'chorus',
          'content': widget.hymn.chorus,
        });
      }
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    _controlsTimer?.cancel();
    if (_showControls) {
      _controlsTimer = Timer(const Duration(seconds: 4), () {
        if (mounted && _showControls) {
          setState(() => _showControls = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Note: Presentation mode is ALWAYS Dark Mode by design
    const isDark = true;

    return Scaffold(
      backgroundColor: Colors.black, // Pure OLED Black
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: GestureDetector(
        onTap: _toggleControls,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            // 1. Refined Spotlight
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.4,
                    colors: [
                      Color(0xFF1C1C1E), // Subtle dark grey center
                      Colors.black, // Fade to black
                    ],
                    stops: [0.0, 1.0],
                  ),
                ),
              ),
            ),

            // 2. Content
            PageView.builder(
              key: const Key('presentation_page_view'),
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _currentSlide = i),
              itemBuilder: (_, index) {
                final slide = _slides[index];
                if (slide['type'] == 'title') {
                  return _buildTitleSlide(isDark);
                } else {
                  return _buildLyricsSlide(
                    content: slide['content'],
                    label: slide['type'] == 'chorus'
                        ? 'CHORUS'
                        : 'VERSE ${slide['index']}',
                    isChorus: slide['type'] == 'chorus',
                    isDark: isDark,
                  );
                }
              },
            ),

            // 3. Controls (Frosted Glass)
            IgnorePointer(
              ignoring: !_showControls,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: 300.ms,
                child: _buildControlsOverlay(isDark),
              ),
            ),

            // 4. Minimal Progress
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.2,
                duration: 300.ms,
                child: LinearProgressIndicator(
                  value: (_currentSlide + 1) / _slides.length,
                  minHeight: 4.h,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation(
                    AppTheme.primary(isDark), // Use Semantic Primary (Sapphire)
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSlide(bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppTheme.primary(isDark),
                borderRadius: BorderRadius.circular(2),
              ),
            ).animate().scaleX(duration: 600.ms, curve: Curves.easeOut),
            SizedBox(height: 32.h),
            Text(
              'HYMN ${widget.hymn.number}',
              style: TextStyle(
                color: AppTheme.textSecondary(isDark),
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 4,
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
            SizedBox(height: 24.h),
            Text(
              widget.hymn.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimary(isDark),
                fontSize: 40.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Serif',
                height: 1.1,
              ),
            ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
            if (widget.hymn.author.isNotEmpty) ...[
              SizedBox(height: 24.h),
              Text(
                widget.hymn.author,
                style: TextStyle(
                  color: AppTheme.textSecondary(isDark).withOpacity(0.7),
                  fontSize: 18.sp,
                  fontStyle: FontStyle.italic,
                  fontFamily: 'Serif',
                ),
              ).animate().fadeIn(delay: 400.ms),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLyricsSlide({
    required String content,
    required String label,
    required bool isChorus,
    required bool isDark,
  }) {
    // Semantic colors for text
    final textColor = isChorus
        ? const Color(
            0xFFE3F2FD) // Slight tint for chorus (keep hardcoded or find separate semantic?)
        : AppTheme.textPrimary(isDark);

    final accentColor = AppTheme.primary(isDark);

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 60.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                margin: EdgeInsets.only(bottom: 40.h),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isChorus
                        ? accentColor.withOpacity(0.5)
                        : Colors.white.withOpacity(0.2),
                  ),
                  borderRadius: BorderRadius.circular(100),
                  color: isChorus
                      ? accentColor.withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isChorus ? accentColor : Colors.white70,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor, // Use local textColor variable
                  fontSize: 32.sp,
                  height: 1.6,
                  fontWeight: isChorus ? FontWeight.w500 : FontWeight.w400,
                  fontFamily: 'Serif',
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.5),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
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

  Widget _buildControlsOverlay(bool isDark) {
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 20.h,
            right: 20.w,
            child: _glassButton(
              icon: Icons.close_rounded,
              onTap: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            bottom: 40.h,
            left: 0,
            right: 0,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.format_quote_rounded,
                            color: Colors.white70, size: 16.sp),
                        SizedBox(width: 12.w),
                        Text(
                          '${_currentSlide + 1} / ${_slides.length}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Icon(icon, color: Colors.white, size: 24.sp),
            ),
          ),
        ),
      ),
    );
  }
}
