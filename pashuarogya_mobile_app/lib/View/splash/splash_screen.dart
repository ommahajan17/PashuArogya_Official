import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../Model/app/brand.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onFinished, super.key});
  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  VideoPlayerController? _video;
  Timer? _safetyFallbackTimer;
  Timer? _phaseTimer;
  bool _finished = false;
  bool _videoReady = false;
  bool _showVideo = false;

  late final AnimationController _brandAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final AnimationController _pulseAnim;
  late final Animation<double> _glowScale;

  @override
  void initState() {
    super.initState();

    // Smooth entrance animation for brand elements
    _brandAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _brandAnim, curve: Curves.easeOutCubic));

    _fadeAnim = CurvedAnimation(parent: _brandAnim, curve: Curves.easeIn);

    // Subtle ambient breathing pulse for the logo glow
    _pulseAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowScale = Tween<double>(
      begin: 0.95,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _pulseAnim, curve: Curves.easeInOut));

    _brandAnim.forward();

    // Pre-initialize video in background immediately while native/app splash displays
    _prewarmVideo();

    // Display app brand splash for 1.0 second, then transition smoothly into video
    _phaseTimer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted || _finished) return;
      if (_videoReady && _video != null) {
        setState(() => _showVideo = true);
        _video?.play();
      } else {
        // If video takes a moment to decode, wait until it signals ready
        _showVideo = true;
      }
    });

    // High-resilience fallback (12s) to prevent any hang on devices without H.264
    _safetyFallbackTimer = Timer(const Duration(seconds: 12), _complete);
  }

  Future<void> _prewarmVideo() async {
    try {
      final player = VideoPlayerController.asset(
        'assets/videos/pashuarogya_splash.mp4',
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _video = player;
      await player.initialize();
      if (!mounted) return;

      await player.setVolume(0);
      player.addListener(_onVideoTick);

      setState(() {
        _videoReady = true;
        // If 1s has already passed while decoding, start playback immediately
        if (_showVideo) {
          player.play();
        }
      });
    } catch (e) {
      debugPrint('Video splash initialization note: $e');
      // If asset video fails to load, gracefully transition after brand splash
      _safetyFallbackTimer?.cancel();
      _safetyFallbackTimer = Timer(
        const Duration(milliseconds: 1800),
        _complete,
      );
    }
  }

  void _onVideoTick() {
    if (!mounted || _finished || _video == null) return;
    final val = _video!.value;
    if (val.isInitialized && val.duration.inMilliseconds > 200) {
      if (val.position >= val.duration - const Duration(milliseconds: 100) ||
          (val.position > Duration.zero &&
              !val.isPlaying &&
              val.position >= val.duration)) {
        _complete();
      }
    }
  }

  void _complete() {
    if (_finished) return;
    _finished = true;
    _phaseTimer?.cancel();
    _safetyFallbackTimer?.cancel();
    _video?.removeListener(_onVideoTick);
    if (mounted) {
      HapticFeedback.lightImpact();
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _safetyFallbackTimer?.cancel();
    _brandAnim.dispose();
    _pulseAnim.dispose();
    _video?.removeListener(_onVideoTick);
    _video?.dispose();
    super.dispose();
  }

  Widget _buildBrandContent() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _glowScale,
              builder: (context, child) => Transform.scale(
                scale: _glowScale.value,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Brand.green.withValues(alpha: 0.22),
                        blurRadius: 36,
                        spreadRadius: 8,
                      ),
                      BoxShadow(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                        blurRadius: 56,
                        spreadRadius: 16,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        'assets/images/pashuarogya_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'PashuArogya',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Brand.forest,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Brand.pale,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Brand.green.withValues(alpha: 0.2)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: Brand.green,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'AI-Powered Preventive Healthcare',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Brand.forest,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Phase 1: Centered branded splash content
          Center(child: _buildBrandContent()),

          // Phase 2: Ultra-smooth cross-faded video presentation
          if (_video != null && _videoReady && _showVideo)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              opacity: _showVideo ? 1.0 : 0.0,
              child: ColoredBox(
                color: Colors.white,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _video!.value.size.width > 0
                        ? _video!.value.size.width
                        : MediaQuery.of(context).size.width,
                    height: _video!.value.size.height > 0
                        ? _video!.value.size.height
                        : MediaQuery.of(context).size.height,
                    child: VideoPlayer(_video!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
