import 'package:material_ui/material_ui.dart';
import 'pashu_app_states.dart';

/// Lightweight, dependency-free animations for PashuArogya.
/// Uses Flutter's built-in animation system: no Lottie, Rive, GIF, or assets.
enum PashuAnimationType {
  healthScan,
  success,
  offline,
  emptyAnimals,
  error,
  heartbeat,
  loading,
}

class PashuAnimation extends StatefulWidget {
  const PashuAnimation({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.size = 132,
    this.primaryColor = const Color(0xFF087443),
    this.secondaryColor = const Color(0xFF78BE45),
    this.showText = true,
    this.onRetry,
  });

  final PashuAnimationType type;
  final String? title;
  final String? message;
  final double size;
  final Color primaryColor;
  final Color secondaryColor;
  final bool showText;
  final VoidCallback? onRetry;

  @override
  State<PashuAnimation> createState() => _PashuAnimationState();
}

class _PashuAnimationState extends State<PashuAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _rotation;
  late final AnimationController _entry;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    )..repeat(reverse: true);
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..forward();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _rotation.dispose();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = _iconFor(widget.type);
    final colors = _colorsFor(widget.type);

    return FadeTransition(
      opacity: CurvedAnimation(parent: _entry, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(
          begin: 0.92,
          end: 1,
        ).animate(CurvedAnimation(parent: _entry, curve: Curves.easeOutBack)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: _artwork(icon, colors),
            ),
            if (widget.showText) ...[
              const SizedBox(height: 18),
              Text(
                widget.title ?? _titleFor(widget.type),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF123C2A),
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.type == PashuAnimationType.loading) ...[
                const SizedBox(height: 14),
                const PashuLoadingDots(count: 4),
              ] else ...[
                const SizedBox(height: 7),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    widget.message ?? _messageFor(widget.type),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: const Color(0xFF66756C), height: 1.45),
                  ),
                ),
              ],
              if (widget.type == PashuAnimationType.error &&
                  widget.onRetry != null) ...[
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: widget.onRetry,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF087443),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _artwork(IconData icon, _Palette colors) {
    switch (widget.type) {
      case PashuAnimationType.healthScan:
        return AnimatedBuilder(
          animation: Listenable.merge([_rotation, _pulse]),
          builder: (context, child) => Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulse sonar wave 1
              Container(
                width: widget.size * (0.85 + (_pulse.value * 0.15)),
                height: widget.size * (0.85 + (_pulse.value * 0.15)),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.secondaryColor.withValues(alpha: 0.08 * (1.0 - _pulse.value)),
                  border: Border.all(
                    color: widget.secondaryColor.withValues(alpha: 0.25 * (1.0 - _pulse.value)),
                    width: 1.5,
                  ),
                ),
              ),
              // Inner radar background
              _circle(widget.size * 0.82, colors.background),
              // Rotating outer radar beam
              Transform.rotate(
                angle: _rotation.value * 6.283185307,
                child: Container(
                  width: widget.size * 0.82,
                  height: widget.size * 0.82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.secondaryColor.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: widget.secondaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: widget.secondaryColor,
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Counter-rotating dashed guide ring
              Transform.rotate(
                angle: -_rotation.value * 3.14159,
                child: Container(
                  width: widget.size * 0.62,
                  height: widget.size * 0.62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.primaryColor.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              // Center pulsating biometric icon
              Transform.scale(
                scale: 0.94 + (_pulse.value * 0.08),
                child: Container(
                  width: widget.size * 0.44,
                  height: widget.size * 0.44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.primaryColor,
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor.withValues(alpha: 0.35),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: widget.size * 0.25,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

      case PashuAnimationType.success:
      case PashuAnimationType.heartbeat:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => Transform.scale(
            scale: 0.92 + (_pulse.value * 0.08),
            child: _circleWithIcon(
              widget.size * 0.78,
              colors.background,
              icon,
              colors.foreground,
              widget.size * 0.48,
            ),
          ),
        );

      case PashuAnimationType.offline:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => Transform.scale(
            scale: 0.96 + (_pulse.value * 0.04),
            child: _circleWithIcon(
              widget.size * 0.78,
              colors.background,
              icon,
              colors.foreground,
              widget.size * 0.44,
            ),
          ),
        );

      case PashuAnimationType.emptyAnimals:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -3 * _pulse.value),
            child: CowLineArtIllustration(size: widget.size * 0.95),
          ),
        );

      case PashuAnimationType.error:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) => Transform.scale(
            scale: 0.96 + (_pulse.value * 0.04),
            child: _circleWithIcon(
              widget.size * 0.78,
              colors.background,
              icon,
              colors.foreground,
              widget.size * 0.44,
            ),
          ),
        );

      case PashuAnimationType.loading:
        return PashuLoadingLogo(
          size: widget.size,
          animatePulse: true,
        );
    }
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _circleWithIcon(
    double size,
    Color background,
    IconData icon,
    Color foreground,
    double iconSize,
  ) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: foreground.withValues(alpha: 0.15), width: 2),
      ),
      child: Icon(icon, size: iconSize, color: foreground),
    );
  }

  IconData _iconFor(PashuAnimationType type) {
    switch (type) {
      case PashuAnimationType.healthScan:
        return Icons.health_and_safety_rounded;
      case PashuAnimationType.success:
        return Icons.check_rounded;
      case PashuAnimationType.offline:
        return Icons.wifi_rounded;
      case PashuAnimationType.emptyAnimals:
        return Icons.pets_rounded;
      case PashuAnimationType.error:
        return Icons.warning_amber_rounded;
      case PashuAnimationType.heartbeat:
        return Icons.favorite_rounded;
      case PashuAnimationType.loading:
        return Icons.hourglass_top_rounded;
    }
  }

  String _titleFor(PashuAnimationType type) {
    switch (type) {
      case PashuAnimationType.healthScan:
        return 'Checking animal health';
      case PashuAnimationType.success:
        return 'Completed successfully';
      case PashuAnimationType.offline:
        return 'You are offline';
      case PashuAnimationType.emptyAnimals:
        return 'No animals yet';
      case PashuAnimationType.error:
        return 'Something went wrong';
      case PashuAnimationType.heartbeat:
        return 'Care for every animal';
      case PashuAnimationType.loading:
        return 'Loading data...';
    }
  }

  String _messageFor(PashuAnimationType type) {
    switch (type) {
      case PashuAnimationType.healthScan:
        return 'Please wait while we review the submitted information.';
      case PashuAnimationType.success:
        return 'Your information has been saved.';
      case PashuAnimationType.offline:
        return 'Some features may be limited';
      case PashuAnimationType.emptyAnimals:
        return 'Add your first animal';
      case PashuAnimationType.error:
        return 'Please try again';
      case PashuAnimationType.heartbeat:
        return 'Preventive care for healthier animals and happier farmers.';
      case PashuAnimationType.loading:
        return 'Please wait while we fetch the latest records.';
    }
  }

  _Palette _colorsFor(PashuAnimationType type) {
    switch (type) {
      case PashuAnimationType.healthScan:
      case PashuAnimationType.heartbeat:
      case PashuAnimationType.emptyAnimals:
        return _Palette(
          background: const Color(0xFFE7F5EC),
          foreground: widget.primaryColor,
        );
      case PashuAnimationType.success:
        return const _Palette(
          background: Color(0xFFE4F6E9),
          foreground: Color(0xFF16834A),
        );
      case PashuAnimationType.offline:
        return const _Palette(
          background: Color(0xFFFEE2E2),
          foreground: Color(0xFFDC2626),
        );
      case PashuAnimationType.error:
        return const _Palette(
          background: Color(0xFFFEE2E2),
          foreground: Color(0xFFDC2626),
        );
      case PashuAnimationType.loading:
        return const _Palette(
          background: Color(0xFFE7F5EC),
          foreground: Color(0xFF16834A),
        );
    }
  }
}

class _Palette {
  const _Palette({required this.background, required this.foreground});
  final Color background;
  final Color foreground;
}
