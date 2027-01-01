import 'package:material_ui/material_ui.dart';

import '../Model/app/brand.dart';
import 'pashu_loading.dart';

export 'pashu_loading.dart';

/// Available standard app states in PashuArogya design system
enum AppStateType {
  loading,
  empty,
  error,
  offline,
}

// -----------------------------------------------------------------------------
// 1. Line-Art Cow Illustration for Empty State (Image 1)
// -----------------------------------------------------------------------------

class _CowLineArtPainter extends CustomPainter {
  const _CowLineArtPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Cow silhouette path: back curve, tail, head profile with horns
    final bodyPath = Path();
    // Start at tail / rump
    bodyPath.moveTo(w * 0.16, h * 0.50);
    bodyPath.quadraticBezierTo(w * 0.14, h * 0.58, w * 0.18, h * 0.60);
    // Back arch
    bodyPath.cubicTo(w * 0.28, h * 0.28, w * 0.52, h * 0.18, w * 0.70, h * 0.32);
    // Horn / ear detail
    bodyPath.lineTo(w * 0.74, h * 0.24);
    bodyPath.lineTo(w * 0.78, h * 0.34);
    // Muzzle / neck
    bodyPath.quadraticBezierTo(w * 0.88, h * 0.44, w * 0.82, h * 0.54);
    bodyPath.quadraticBezierTo(w * 0.74, h * 0.58, w * 0.70, h * 0.50);

    // Front leg stroke
    final frontLeg = Path();
    frontLeg.moveTo(w * 0.34, h * 0.54);
    frontLeg.lineTo(w * 0.44, h * 0.68);
    frontLeg.lineTo(w * 0.32, h * 0.86);

    // Badge circle on bottom right (as in Image 1)
    final badgeCenter = Offset(w * 0.68, h * 0.72);
    final badgeRadius = w * 0.18;

    // Draw silhouette
    canvas.drawPath(bodyPath, stroke);
    canvas.drawPath(frontLeg, stroke);

    // Draw badge with tick mark
    canvas.drawCircle(badgeCenter, badgeRadius, fill);
    canvas.drawCircle(badgeCenter, badgeRadius, stroke);

    // Checkmark inside badge
    final checkPath = Path();
    checkPath.moveTo(badgeCenter.dx - badgeRadius * 0.42, badgeCenter.dy - badgeRadius * 0.05);
    checkPath.lineTo(badgeCenter.dx - badgeRadius * 0.08, badgeCenter.dy + badgeRadius * 0.35);
    checkPath.lineTo(badgeCenter.dx + badgeRadius * 0.42, badgeCenter.dy - badgeRadius * 0.32);
    canvas.drawPath(checkPath, stroke);
  }

  @override
  bool shouldRepaint(covariant _CowLineArtPainter oldDelegate) => oldDelegate.color != color;
}

class CowLineArtIllustration extends StatelessWidget {
  const CowLineArtIllustration({
    super.key,
    this.size = 110.0,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final strokeColor = color ?? (isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488));

    return SizedBox(
      width: size,
      height: size * 0.85,
      child: CustomPaint(
        painter: _CowLineArtPainter(color: strokeColor),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. Empty State View & Card (Image 1)
// -----------------------------------------------------------------------------

class PashuEmptyView extends StatelessWidget {
  const PashuEmptyView({
    super.key,
    this.headerTitle,
    this.title = 'No animals yet',
    this.subtitle = 'Add your first animal',
    this.buttonText = 'Add Animal',
    this.onAction,
    this.illustration,
    this.isCard = false,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onAction;
  final Widget? illustration;
  final bool isCard;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Brand.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? Brand.darkMuted : Brand.muted;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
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
          const SizedBox(height: 22),
        ],

        // Illustration
        illustration ?? const CowLineArtIllustration(size: 110),
        const SizedBox(height: 20),

        // Title
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: headingColor,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 5),

        // Subtitle
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),

        if (buttonText != null && buttonText!.isNotEmpty && onAction != null) ...[
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF15803D) : Brand.forest,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              child: Text(buttonText!),
            ),
          ),
        ],
      ],
    );

    if (isCard) {
      return _cardWrapper(context, isDark, content);
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
    );
  }
}

class PashuEmptyCard extends StatelessWidget {
  const PashuEmptyCard({
    super.key,
    this.headerTitle,
    this.title = 'No animals yet',
    this.subtitle = 'Add your first animal',
    this.buttonText = 'Add Animal',
    this.onAction,
    this.illustration,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onAction;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    return PashuEmptyView(
      headerTitle: headerTitle,
      title: title,
      subtitle: subtitle,
      buttonText: buttonText,
      onAction: onAction,
      illustration: illustration,
      isCard: true,
    );
  }
}

// -----------------------------------------------------------------------------
// 3. Error State View & Card (Image 2)
// -----------------------------------------------------------------------------

class PashuErrorView extends StatelessWidget {
  const PashuErrorView({
    super.key,
    this.headerTitle,
    this.title = 'Something went wrong',
    this.subtitle = 'Please try again',
    this.buttonText = 'Retry',
    this.onRetry,
    this.isCard = false,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onRetry;
  final bool isCard;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Brand.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? Brand.darkMuted : Brand.muted;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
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
          const SizedBox(height: 20),
        ],

        // Horizontal Row: Warning triangle badge + Text (matching Image 2)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Red warning badge
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFEE2E2),
                border: Border.all(color: const Color(0xFFFECACA), width: 1.2),
              ),
              child: const Center(
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFDC2626),
                  size: 34,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: headingColor,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        if (buttonText != null && buttonText!.isNotEmpty && onRetry != null) ...[
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF15803D) : Brand.forest,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              child: Text(buttonText!),
            ),
          ),
        ],
      ],
    );

    if (isCard) {
      return _cardWrapper(context, isDark, content);
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
    );
  }
}

class PashuErrorCard extends StatelessWidget {
  const PashuErrorCard({
    super.key,
    this.headerTitle,
    this.title = 'Something went wrong',
    this.subtitle = 'Please try again',
    this.buttonText = 'Retry',
    this.onRetry,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return PashuErrorView(
      headerTitle: headerTitle,
      title: title,
      subtitle: subtitle,
      buttonText: buttonText,
      onRetry: onRetry,
      isCard: true,
    );
  }
}

// -----------------------------------------------------------------------------
// 4. Offline State View & Card (Image 3)
// -----------------------------------------------------------------------------

class PashuOfflineView extends StatelessWidget {
  const PashuOfflineView({
    super.key,
    this.headerTitle,
    this.title = 'You are offline',
    this.subtitle = 'Some features may be limited',
    this.buttonText,
    this.onAction,
    this.icon = Icons.wifi_rounded,
    this.isCard = false,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onAction;
  final IconData? icon;
  final bool isCard;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final headingColor = isDark ? Brand.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? Brand.darkMuted : Brand.muted;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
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
          const SizedBox(height: 20),
        ],

        // Horizontal Row: Red Wi-Fi badge + Text (matching Image 3)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Red Wi-Fi off badge
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFEE2E2),
                border: Border.all(color: const Color(0xFFFECACA), width: 1.2),
              ),
              child: Center(
                child: Icon(
                  icon ?? Icons.wifi_rounded,
                  color: const Color(0xFFDC2626),
                  size: 32,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: headingColor,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        if (buttonText != null && buttonText!.isNotEmpty && onAction != null) ...[
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF15803D) : Brand.forest,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              child: Text(buttonText!),
            ),
          ),
        ],
      ],
    );

    if (isCard) {
      return _cardWrapper(context, isDark, content);
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
    );
  }
}

class PashuOfflineCard extends StatelessWidget {
  const PashuOfflineCard({
    super.key,
    this.headerTitle,
    this.title = 'You are offline',
    this.subtitle = 'Some features may be limited',
    this.buttonText,
    this.onAction,
    this.icon = Icons.wifi_rounded,
  });

  final String? headerTitle;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return PashuOfflineView(
      headerTitle: headerTitle,
      title: title,
      subtitle: subtitle,
      buttonText: buttonText,
      onAction: onAction,
      icon: icon,
      isCard: true,
    );
  }
}

// -----------------------------------------------------------------------------
// 5. Unified App State Card (Loading, Empty, Error, Offline)
// -----------------------------------------------------------------------------

class PashuAppStateCard extends StatelessWidget {
  const PashuAppStateCard({
    super.key,
    required this.type,
    this.headerTitle,
    this.title,
    this.subtitle,
    this.buttonText,
    this.onAction,
    this.animate = true,
  });

  final AppStateType type;
  final String? headerTitle;
  final String? title;
  final String? subtitle;
  final String? buttonText;
  final VoidCallback? onAction;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case AppStateType.loading:
        return PashuLoadingCard(
          headerTitle: headerTitle ?? 'App States',
          message: title ?? 'Loading data...',
          animate: animate,
        );

      case AppStateType.empty:
        return PashuEmptyCard(
          headerTitle: headerTitle,
          title: title ?? 'No animals yet',
          subtitle: subtitle ?? 'Add your first animal',
          buttonText: buttonText ?? 'Add Animal',
          onAction: onAction,
        );

      case AppStateType.error:
        return PashuErrorCard(
          headerTitle: headerTitle ?? 'Error State',
          title: title ?? 'Something went wrong',
          subtitle: subtitle ?? 'Please try again',
          buttonText: buttonText ?? 'Retry',
          onRetry: onAction,
        );

      case AppStateType.offline:
        return PashuOfflineCard(
          headerTitle: headerTitle ?? 'Offline State',
          title: title ?? 'You are offline',
          subtitle: subtitle ?? 'Some features may be limited',
          buttonText: buttonText,
          onAction: onAction,
        );
    }
  }
}

// -----------------------------------------------------------------------------
// Card Frame Utility
// -----------------------------------------------------------------------------

Widget _cardWrapper(BuildContext context, bool isDark, Widget content) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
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
