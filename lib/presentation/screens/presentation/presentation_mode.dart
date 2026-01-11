// 🎯 Premium Presentation Mode - Cinematic Worship Experience
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/hymn.dart';

class PresentationMode extends StatefulWidget {
  const PresentationMode({super.key, required this.hymn});
  final Hymn hymn;

  @override
  State<PresentationMode> createState() => _PresentationModeState();
}

class _PresentationModeState extends State<PresentationMode> 
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  final List<Map<String, dynamic>> _slides = [];
  Timer? _controlsTimer;
  bool _showControls = false;
  int _currentSlide = 0;
  late AnimationController _breathingController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    
    _buildSlides();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _pageController.dispose();
    _controlsTimer?.cancel();
    _breathingController.dispose();
    super.dispose();
  }

  void _buildSlides() {
    // Title slide
    _slides.add({'type': 'title'});

    // Parse lyrics into verses and chorus
    final verses = widget.hymn.lyrics;
    final chorus = widget.hymn.chorus;

    // If there's a separate chorus field, interleave it with verses
    if (chorus != null && chorus.isNotEmpty) {
      int verseCount = 0;
      for (int i = 0; i < verses.length; i++) {
        final verse = verses[i].trim();
        if (verse.isEmpty) continue;

        verseCount++;

        // 1. Add Verse Slide
        _slides.add({
          'type': 'verse',
          'content': verse,
          'index': verseCount,
        });

        // 2. Add Chorus Slide (Always add after every verse)
        _slides.add({
          'type': 'chorus',
          'content': chorus,
          'index': verseCount,
        });
      }
    } else {
      // No separate chorus field, check if verses start with "Chorus:"
      int verseCount = 0;
      for (int i = 0; i < verses.length; i++) {
        final verse = verses[i].trim();
        if (verse.isEmpty) continue;

        final isChorus = verse.toLowerCase().startsWith('chorus');
        if (!isChorus) verseCount++;

        final cleanContent = isChorus
            ? verse.replaceFirst(RegExp(r'chorus:?\s*', caseSensitive: false), '')
            : verse;

        _slides.add({
          'type': isChorus ? 'chorus' : 'verse',
          'content': cleanContent,
          'index': verseCount,
        });
      }
    }
  }
  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    _controlsTimer?.cancel();
    if (_showControls) {
      _controlsTimer = Timer(const Duration(seconds: 5), () {
        if (mounted && _showControls) {
          setState(() => _showControls = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const isDark = true; // Always dark for presentation

    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: GestureDetector(
        onTap: _toggleControls,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            // Atmospheric Background
            _buildAtmosphericBackground(),

            // Slides
            PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _currentSlide = i),
              itemBuilder: (_, index) {
                final slide = _slides[index];
                return SafeArea(
                  minimum: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 32,
                  ),
                  child: slide['type'] == 'title'
                      ? _buildTitleSlide()
                      : _buildLyricsSlide(
                          content: slide['content'],
                          label: slide['type'] == 'chorus'
                              ? 'CHORUS'
                              : 'VERSE ${slide['index']}',
                          isChorus: slide['type'] == 'chorus',
                        ),
                );
              },
            ),

            // Controls Overlay
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: _buildControlsOverlay(context),
              ),
            ),

            // Progress Indicator
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primary(isDark),
                        AppTheme.accent(isDark),
                      ],
                    ),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (_currentSlide + 1) / _slides.length,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Atmospheric Background with subtle animation
  Widget _buildAtmosphericBackground() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _breathingController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (_breathingController.value * 0.05),
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Color(0xFF1A1612), // Warm very dark brown
                    Color(0xFF0D0D0D), // Near black
                    Colors.black,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Premium Title Slide
  Widget _buildTitleSlide() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Number Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.primary(true).withOpacity(0.4),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              'HYMN ${widget.hymn.number}',
              style: const TextStyle(
                fontFamily: 'SF Pro Text',
                color: Color(0xFFD4AF37), // Gold
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),
          ).animate(onPlay: (controller) => controller.forward())
            .fadeIn(duration: 800.ms, delay: 200.ms)
            .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),

          const SizedBox(height: 48),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              widget.hymn.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Georgia',
                color: Colors.white,
                fontSize: 56,
                fontWeight: FontWeight.w400,
                height: 1.15,
                letterSpacing: -1.5,
                shadows: [
                  Shadow(
                    color: Colors.black87,
                    offset: Offset(0, 4),
                    blurRadius: 20,
                  ),
                  Shadow(
                    color: Colors.black54,
                    offset: Offset(0, 8),
                    blurRadius: 40,
                  ),
                ],
              ),
            ),
          ).animate(onPlay: (controller) => controller.forward())
            .fadeIn(duration: 800.ms, delay: 400.ms)
            .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic),

          if (widget.hymn.subtitle?.isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 64),
              child: Text(
                widget.hymn.subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  color: Color(0xFFBBBBBB),
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(0, 2),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ).animate(onPlay: (controller) => controller.forward())
              .fadeIn(duration: 800.ms, delay: 600.ms),
          ],

          if (widget.hymn.author.isNotEmpty) ...[
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.hymn.author,
                style: const TextStyle(
                  fontFamily: 'SF Pro Text',
                  color: Color(0xFF999999),
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                ),
              ),
            ).animate(onPlay: (controller) => controller.forward())
              .fadeIn(duration: 800.ms, delay: 800.ms),
          ],
        ],
      ),
    );
  }

  // Premium Lyrics Slide
  Widget _buildLyricsSlide({
    required String content,
    required String label,
    required bool isChorus,
  }) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Verse/Chorus Label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isChorus
                    ? AppTheme.accent(true).withOpacity(0.15)
                    : Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: isChorus
                    ? Border.all(
                        color: AppTheme.accent(true).withOpacity(0.3),
                        width: 1,
                      )
                    : null,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'SF Pro Text',
                  color: isChorus
                      ? AppTheme.accent(true)
                      : Colors.white.withOpacity(0.3),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.0,
                ),
              ),
            ).animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.1, end: 0),

            const SizedBox(height: 40),

            // Lyrics Content
            Container(
              padding: isChorus
                  ? const EdgeInsets.only(left: 32)
                  : EdgeInsets.zero,
              decoration: isChorus
                  ? BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: AppTheme.accent(true).withOpacity(0.4),
                          width: 3,
                        ),
                      ),
                    )
                  : null,
              child: Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  color: isChorus
                      ? const Color(0xFFFFECB3) // Warm amber for chorus
                      : Colors.white,
                  fontSize: 40,
                  height: 1.7,
                  fontWeight: isChorus ? FontWeight.w500 : FontWeight.w400,
                  fontStyle: isChorus ? FontStyle.italic : FontStyle.normal,
                  letterSpacing: -0.5,
                  shadows: const [
                    Shadow(
                      color: Colors.black,
                      offset: Offset(1, 1),
                      blurRadius: 3,
                    ),
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(0, 4),
                      blurRadius: 16,
                    ),
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(0, 8),
                      blurRadius: 32,
                    ),
                  ],
                ),
              ),
            ).animate()
              .fadeIn(duration: 600.ms, delay: 200.ms)
              .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }

  // Controls Overlay
  Widget _buildControlsOverlay(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Close Button
          Positioned(
            top: 24,
            right: 24,
            child: _buildGlassButton(
              icon: Icons.close_rounded,
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context);
              },
            ).animate()
              .fadeIn(duration: 300.ms)
              .scale(begin: const Offset(0.8, 0.8)),
          ),

          // Navigation Hints
          if (_currentSlide > 0)
            Positioned(
              left: 24,
              top: 0,
              bottom: 0,
              child: Center(
                child: _buildGlassButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                    );
                  },
                ).animate()
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              ),
            ),

          if (_currentSlide < _slides.length - 1)
            Positioned(
              right: 24,
              top: 0,
              bottom: 0,
              child: Center(
                child: _buildGlassButton(
                  icon: Icons.arrow_forward_ios_rounded,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                    );
                  },
                ).animate()
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              ),
            ),

          // Slide Counter
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${_currentSlide + 1} / ${_slides.length}',
                      style: const TextStyle(
                        fontFamily: 'SF Pro Text',
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ).animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.2, end: 0),
            ),
          ),
        ],
      ),
    );
  }

  // Glass Button Component
  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}