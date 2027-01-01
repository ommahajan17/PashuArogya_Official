import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../Model/app/app_state.dart';
import '../Model/app/brand.dart';
import '../Services/network_connectivity_service.dart';

// -----------------------------------------------------------------------------
// 1. Loading State — PashuArogya animated emblem + "Loading your data..."
// -----------------------------------------------------------------------------

class AppLoadingStateView extends StatefulWidget {
  const AppLoadingStateView({
    super.key,
    this.message = 'Loading your data...',
    this.compact = false,
    this.animate = true,
    this.onDarkSurface = false,
  });

  final String message;
  final bool compact;
  final bool animate;
  final bool onDarkSurface;

  @override
  State<AppLoadingStateView> createState() => _AppLoadingStateViewState();
}

class _AppLoadingStateViewState extends State<AppLoadingStateView>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(AppLoadingStateView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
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
    final isDark = widget.onDarkSurface || Brand.isDark(context);
    final emblemSize = widget.compact ? 62.0 : 88.0;
    final textColor = widget.onDarkSurface
        ? Colors.white.withValues(alpha: 0.92)
        : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B));

    Widget logo = Image.asset(
      'assets/images/pashuarogya_logo_transparent.png',
      width: emblemSize * 0.86,
      height: emblemSize * 0.86,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        Icons.pets_rounded,
        size: emblemSize * 0.52,
        color: isDark ? const Color(0xFF4ADE80) : Brand.forest,
      ),
    );

    Widget animatedEmblem;
    if (_controller == null || !widget.animate) {
      animatedEmblem = SizedBox(
        width: emblemSize,
        height: emblemSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(emblemSize, emblemSize),
              painter: _LoadingArcPainter(
                color: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                progress: 0.25,
              ),
            ),
            logo,
          ],
        ),
      );
    } else {
      animatedEmblem = AnimatedBuilder(
        animation: _controller!,
        builder: (context, child) {
          final pulse = 0.97 + 0.04 * math.sin(_controller!.value * 2 * math.pi);
          return SizedBox(
            width: emblemSize,
            height: emblemSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(emblemSize, emblemSize),
                  painter: _LoadingArcPainter(
                    color: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                    progress: _controller!.value,
                  ),
                ),
                Transform.scale(scale: pulse, child: child),
              ],
            ),
          );
        },
        child: logo,
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(widget.compact ? 12 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            animatedEmblem,
            SizedBox(height: widget.compact ? 10 : 14),
            Text(
              AppLanguage.t(widget.message),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: widget.compact ? 12.5 : 14.5,
                fontWeight: FontWeight.w600,
                color: textColor,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingArcPainter extends CustomPainter {
  const _LoadingArcPainter({
    required this.color,
    required this.progress,
  });

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 2.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    final startAngle = (progress * 2 * math.pi) - (math.pi / 2);
    canvas.drawArc(rect, startAngle, math.pi * 0.65, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _LoadingArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// -----------------------------------------------------------------------------
// 2. Empty State — Green Cow Line-Art + "No cases yet" / "New cases will appear here"
// -----------------------------------------------------------------------------

class AppEmptyCasesStateView extends StatelessWidget {
  const AppEmptyCasesStateView({
    super.key,
    this.title = 'No cases yet',
    this.subtitle = 'New cases will appear here',
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final lineColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
    final titleColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subtitleColor = isDark ? Brand.darkMuted : const Color(0xFF64748B);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: compact ? 18 : 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: compact ? 86 : 104,
              height: compact ? 74 : 90,
              child: CustomPaint(
                key: const Key('empty_cases_cow_illustration'),
                painter: _EmptyCasesCowPainter(color: lineColor),
              ),
            ),
            SizedBox(height: compact ? 12 : 16),
            Text(
              AppLanguage.t(title),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 15.5 : 17.5,
                fontWeight: FontWeight.w800,
                color: titleColor,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              AppLanguage.t(subtitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 12.5 : 13.5,
                fontWeight: FontWeight.w500,
                color: subtitleColor,
                height: 1.35,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  side: BorderSide(
                    color: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
                child: Text(
                  AppLanguage.t(actionLabel!),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyCasesCowPainter extends CustomPainter {
  const _EmptyCasesCowPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final softFill = Paint()
      ..color = color.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Minimalist green cow head & body outline facing left (matching Image 2)
    final cowBody = Path()
      // Back & shoulder curve from right toward head
      ..moveTo(w * 0.64, h * 0.42)
      ..quadraticBezierTo(w * 0.50, h * 0.22, w * 0.36, h * 0.18)
      // Horn / ear tuft
      ..lineTo(w * 0.31, h * 0.10)
      ..lineTo(w * 0.28, h * 0.22)
      ..lineTo(w * 0.20, h * 0.24)
      // Muzzle facing left
      ..quadraticBezierTo(w * 0.14, h * 0.34, w * 0.19, h * 0.41)
      ..quadraticBezierTo(w * 0.25, h * 0.44, w * 0.30, h * 0.39)
      // Neck & front leg
      ..quadraticBezierTo(w * 0.36, h * 0.50, w * 0.34, h * 0.68)
      ..lineTo(w * 0.24, h * 0.72)
      ..lineTo(w * 0.38, h * 0.72);
    canvas.drawPath(cowBody, stroke);

    // Subtle ear/eye accent dot
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.27, h * 0.30), 2.1, dotPaint);

    // Concentric empty-state ring badge on bottom right (matching Image 2)
    final ringCenter = Offset(w * 0.66, h * 0.63);
    final outerRadius = w * 0.22;
    final innerRadius = w * 0.085;

    canvas.drawCircle(ringCenter, outerRadius, softFill);
    canvas.drawCircle(ringCenter, outerRadius, stroke);
    canvas.drawCircle(ringCenter, innerRadius, stroke);
  }

  @override
  bool shouldRepaint(covariant _EmptyCasesCowPainter oldDelegate) =>
      oldDelegate.color != color;
}

// -----------------------------------------------------------------------------
// 3. Error State — Red Warning Triangle + "Something went wrong" + Green Retry
// -----------------------------------------------------------------------------

class AppErrorStateView extends StatelessWidget {
  const AppErrorStateView({
    super.key,
    this.title = 'Something went wrong',
    this.subtitle = 'Please try again',
    this.buttonText = 'Retry',
    this.onRetry,
    this.compact = false,
    this.onDarkSurface = false,
  });

  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback? onRetry;
  final bool compact;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final isDark = onDarkSurface || Brand.isDark(context);
    final titleColor = onDarkSurface
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF1E293B));
    final subtitleColor = onDarkSurface
        ? Colors.white70
        : (isDark ? Brand.darkMuted : const Color(0xFF64748B));

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 16 : 24,
          vertical: compact ? 14 : 28,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: const Color(0xFFEF4444),
                size: compact ? 48 : 66,
              ),
              SizedBox(height: compact ? 8 : 12),
              Text(
                AppLanguage.t(title),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 15 : 17.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                AppLanguage.t(subtitle),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 12.5 : 14,
                  fontWeight: FontWeight.w500,
                  color: subtitleColor,
                ),
              ),
              if (onRetry != null) ...[
                SizedBox(height: compact ? 12 : 18),
                SizedBox(
                  width: double.infinity,
                  height: compact ? 40 : 48,
                  child: ElevatedButton(
                    key: const Key('app_error_retry_btn'),
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isDark ? const Color(0xFF15803D) : Brand.forest,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 13.5 : 15,
                      ),
                    ),
                    child: Text(AppLanguage.t(buttonText)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 4. Offline State — Red Wi-Fi Icon + "You are offline" / "Some features may be limited"
// -----------------------------------------------------------------------------

class AppOfflineBanner extends StatelessWidget {
  const AppOfflineBanner({
    super.key,
    this.isChecking = false,
    this.onRetry,
  });

  final bool isChecking;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Material(
      color: Colors.transparent,
      child: Container(
        key: const Key('app_offline_banner'),
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF7F1D1D)
                : const Color(0xFFFECACA),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.wifi_rounded,
              color: Color(0xFFEF4444),
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLanguage.t('You are offline'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppLanguage.t('Some features may be limited'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Brand.darkMuted : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(width: 6),
              Semantics(
                button: true,
                label: AppLanguage.t('Retry'),
                child: InkWell(
                  key: const Key('app_offline_recheck_btn'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: isChecking ? null : onRetry,
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Center(
                      child: isChecking
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFEF4444),
                              ),
                            )
                          : Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFDC2626),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 5. Global App Connectivity Overlay (mounted in MaterialApp.builder)
// -----------------------------------------------------------------------------

class AppConnectivityGuard extends StatelessWidget {
  const AppConnectivityGuard({
    super.key,
    required this.child,
    this.connectivity,
  });

  final Widget child;
  final NetworkConnectivityService? connectivity;

  @override
  Widget build(BuildContext context) {
    final service = connectivity ?? NetworkConnectivityService.instance;

    return AnimatedBuilder(
      animation: service,
      child: child,
      builder: (context, stableChild) {
        final isOffline = service.isOffline;
        final isDark = Brand.isDark(context);

        return Column(
          children: [
            if (isOffline)
              Container(
                color: isDark ? Brand.darkBg : Brand.cream,
                child: SafeArea(
                  bottom: false,
                  child: AppOfflineBanner(
                    isChecking: service.isChecking,
                    onRetry: () => service.checkNow(),
                  ),
                ),
              ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: isOffline,
                child: stableChild!,
              ),
            ),
          ],
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// 6. Global ErrorWidget Installer — catches widget errors on any page cleanly
// -----------------------------------------------------------------------------

/// Installs the PashuArogya [AppErrorStateView] as Flutter's global
/// [ErrorWidget.builder] so any unexpected build error on any page shows a
/// clean, recoverable Error State instead of Flutter's red/grey crash box.
void installGlobalErrorWidget({VoidCallback? onRetry}) {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return _GlobalFallbackErrorWidget(
      details: details,
      onRetry: onRetry,
    );
  };
}

class _GlobalFallbackErrorWidget extends StatelessWidget {
  const _GlobalFallbackErrorWidget({
    required this.details,
    this.onRetry,
  });

  final FlutterErrorDetails details;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = AppState.instance.effectiveDarkMode;
    final bgColor = isDark ? Brand.darkBg : Brand.cream;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: isDark ? ThemeData.dark() : ThemeData.light(),
        child: Material(
          color: bgColor,
          child: SafeArea(
            child: SingleChildScrollView(
              child: AppErrorStateView(
                onRetry: () {
                  if (onRetry != null) {
                    onRetry!();
                    return;
                  }
                  final navigator = Navigator.maybeOf(context);
                  if (navigator != null && navigator.canPop()) {
                    navigator.pop();
                  } else {
                    AppState.instance.notifyRecovery();
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
