import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../Model/app/brand.dart';

/// 4-dot animated horizontal loader matching the PashuArogya design.
/// The 4 dots pulse in a smooth cascading green wave from left to right.
class PashuLoadingDots extends StatefulWidget {
  const PashuLoadingDots({
    super.key,
    this.count = 4,
    this.dotSize = 9.0,
    this.spacing = 8.0,
    this.color,
    this.animate = true,
  });

  final int count;
  final double dotSize;
  final double spacing;
  final Color? color;
  final bool animate;

  @override
  State<PashuLoadingDots> createState() => _PashuLoadingDotsState();
}

class _PashuLoadingDotsState extends State<PashuLoadingDots>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1250),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(PashuLoadingDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1250),
      )..repeat();
    } else if (!widget.animate && _controller != null) {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final baseColor = widget.color ?? (isDark ? Brand.darkGreen : Brand.green);

    if (_controller == null || !widget.animate) {
      // Static visual state accurately replicating the screenshot's wave:
      // Dot 0: 1.0 (deep green), Dot 1: 0.65, Dot 2: 0.35, Dot 3: 0.18
      const opacities = [1.0, 0.65, 0.35, 0.18];
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.count, (index) {
          final opacity = index < opacities.length ? opacities[index] : 0.2;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
            child: _buildDot(baseColor, opacity, 0.9 + (opacity * 0.15)),
          );
        }),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final progress = _controller!.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.count, (index) {
            // Compute wave phase with smooth offset per dot
            final offset = index / widget.count;
            var t = (progress - offset) % 1.0;
            if (t < 0) t += 1.0;

            // Sine peak: highest at t = 0.5, lowest at edges
            final wave = (math.sin(t * 2 * math.pi - math.pi / 2) + 1.0) / 2.0;
            // Opacity ranges from 0.18 (pale) to 1.0 (deep green)
            final opacity = (0.18 + 0.82 * wave).clamp(0.15, 1.0);
            // Subtle scale pulse (0.85 to 1.12)
            final scale = 0.85 + 0.27 * wave;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
              child: _buildDot(baseColor, opacity, scale),
            );
          }),
        );
      },
    );
  }

  Widget _buildDot(Color color, double opacity, double scale) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: widget.dotSize,
        height: widget.dotSize,
        decoration: BoxDecoration(
          color: color.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Circular brand emblem matching the PashuArogya cattle + cross logo.
class PashuLoadingLogo extends StatefulWidget {
  const PashuLoadingLogo({
    super.key,
    this.size = 86.0,
    this.animatePulse = true,
  });

  final double size;
  final bool animatePulse;

  @override
  State<PashuLoadingLogo> createState() => _PashuLoadingLogoState();
}

class _PashuLoadingLogoState extends State<PashuLoadingLogo>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    if (widget.animatePulse) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PashuLoadingLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animatePulse && _pulseController == null) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat(reverse: true);
    } else if (!widget.animatePulse && _pulseController != null) {
      _pulseController?.dispose();
      _pulseController = null;
    }
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    Widget logoImage = Image.asset(
      'assets/images/pashuarogya_logo_transparent.png',
      fit: BoxFit.contain,
      width: widget.size * 0.88,
      height: widget.size * 0.88,
      errorBuilder: (context, error, stackTrace) => Image.asset(
        'assets/images/pashuarogya_logo.png',
        fit: BoxFit.contain,
        width: widget.size * 0.88,
        height: widget.size * 0.88,
        errorBuilder: (context, error, stackTrace) => _fallbackArtwork(isDark),
      ),
    );

    final baseBadge = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? Brand.darkSurface : Colors.white,
        border: Border.all(
          color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.green.withValues(alpha: isDark ? 0.2 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: ClipOval(child: logoImage)),
    );

    if (_pulseController == null || !widget.animatePulse) {
      return baseBadge;
    }

    return AnimatedBuilder(
      animation: _pulseController!,
      builder: (context, child) {
        final scale = 0.96 + (_pulseController!.value * 0.06);
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: baseBadge,
    );
  }

  Widget _fallbackArtwork(bool isDark) {
    return Container(
      width: widget.size * 0.85,
      height: widget.size * 0.85,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF0F2E20) : const Color(0xFFEAF5E9),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.pets_rounded,
            color: Brand.green,
            size: widget.size * 0.44,
          ),
          Positioned(
            right: widget.size * 0.1,
            bottom: widget.size * 0.12,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_rounded,
                color: Brand.leaf,
                size: widget.size * 0.24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The main loading component matching the user's uploaded screenshot:
/// - Optional top header: "App States"
/// - Centered round logo
/// - "Loading data..." text
/// - 4 animated green dots
class PashuLoadingView extends StatelessWidget {
  const PashuLoadingView({
    super.key,
    this.message = 'Loading data...',
    this.headerTitle,
    this.subMessage,
    this.logoSize = 88.0,
    this.animate = true,
    this.isCard = false,
  });

  /// Text displayed below the logo (default: 'Loading data...')
  final String message;

  /// Optional header text at the top (e.g. 'App States' as seen in screenshot)
  final String? headerTitle;

  /// Optional secondary text below message
  final String? subMessage;

  /// Logo badge diameter
  final double logoSize;

  /// Whether the dots and logo pulse
  final bool animate;

  /// Wrap in an isolated card container
  final bool isCard;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Brand.darkText : const Color(0xFF1E293B);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (headerTitle != null && headerTitle!.isNotEmpty) ...[
          Text(
            headerTitle!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: headingColor,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 24),
        ],

        // 1. Logo Badge
        PashuLoadingLogo(
          size: logoSize,
          animatePulse: animate,
        ),

        const SizedBox(height: 18),

        // 2. Loading text
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: headingColor,
            letterSpacing: -0.1,
          ),
        ),

        if (subMessage != null && subMessage!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
        ],

        const SizedBox(height: 14),

        // 3. 4-Dot Animated Indicator
        PashuLoadingDots(
          count: 4,
          dotSize: 9.0,
          spacing: 8.0,
          animate: animate,
          color: isDark ? Brand.darkGreen : Brand.green,
        ),
      ],
    );

    if (isCard) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: content,
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
    );
  }
}

/// Standalone Card displaying the exact App State from the screenshot.
class PashuLoadingCard extends StatelessWidget {
  const PashuLoadingCard({
    super.key,
    this.headerTitle,
    this.message = 'Loading data...',
    this.animate = true,
  });

  final String? headerTitle;
  final String message;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return PashuLoadingView(
      headerTitle: headerTitle,
      message: message,
      isCard: true,
      animate: animate,
    );
  }
}

/// Modal or dialog overlay for operations requiring full-screen loading.
class PashuLoadingOverlay {
  static void show(
    BuildContext context, {
    String message = 'Loading data...',
    String? headerTitle,
    bool barrierDismissible = false,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        return PopScope(
          canPop: barrierDismissible,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 36),
            child: PashuLoadingView(
              message: message,
              headerTitle: headerTitle,
              isCard: true,
            ),
          ),
        );
      },
    );
  }

  static void hide(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  static Future<T> showDuring<T>(
    BuildContext context,
    Future<T> task, {
    String message = 'Loading data...',
    String? headerTitle,
  }) async {
    show(context, message: message, headerTitle: headerTitle);
    try {
      final result = await task;
      if (context.mounted) hide(context);
      return result;
    } catch (e) {
      if (context.mounted) hide(context);
      rethrow;
    }
  }
}
