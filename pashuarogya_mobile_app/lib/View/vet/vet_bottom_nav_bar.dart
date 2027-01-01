import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

/// Stethoscope custom painter for exact representation of veterinary consult icon
class StethoscopePainter extends CustomPainter {
  const StethoscopePainter({
    required this.color,
    this.strokeWidth = 1.8,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final sx = w / 24.0;
    final sy = h / 24.0;

    // Binaural earpieces
    canvas.drawCircle(Offset(6.5 * sx, 4.5 * sy), 1.2 * sx, fillPaint);
    canvas.drawCircle(Offset(17.5 * sx, 4.5 * sy), 1.2 * sx, fillPaint);

    // Headset tubes curving to Y-junction
    final path = Path();
    path.moveTo(6.5 * sx, 5.5 * sy);
    path.cubicTo(6.5 * sx, 10.5 * sy, 8.5 * sx, 13.5 * sy, 12 * sx, 13.5 * sy);
    path.cubicTo(15.5 * sx, 13.5 * sy, 17.5 * sx, 10.5 * sy, 17.5 * sx, 5.5 * sy);

    // Tubing stem and loop to chest piece
    path.moveTo(12 * sx, 13.5 * sy);
    path.lineTo(12 * sx, 16.5 * sy);
    path.cubicTo(12 * sx, 20 * sy, 16.5 * sx, 20.5 * sy, 16.5 * sx, 17 * sy);
    path.lineTo(16.5 * sx, 14.5 * sy);

    canvas.drawPath(path, strokePaint);

    // Chest piece / diaphragm
    canvas.drawCircle(Offset(16.5 * sx, 13.5 * sy), 2.2 * sx, fillPaint);
  }

  @override
  bool shouldRepaint(covariant StethoscopePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Custom Stethoscope Widget
class StethoscopeIcon extends StatelessWidget {
  const StethoscopeIcon({
    required this.color,
    this.size = 22,
    this.strokeWidth = 1.8,
    super.key,
  });

  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: StethoscopePainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

/// Persistent Floating Bottom Navigation Bar for Veterinarians
/// Matches the design from the veterinary portal specification
class VetBottomNavBar extends StatelessWidget {
  const VetBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    this.isDark = false,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final effectiveDark = isDark || Brand.isDark(context);
    final activeColor = effectiveDark ? const Color(0xFF86EFAC) : Brand.forest;
    final inactiveColor = effectiveDark ? const Color(0xFF94A3B8) : const Color(0xFF334155);
    final bgColor = effectiveDark ? Brand.darkSurface : Colors.white;
    final borderColor = effectiveDark ? Brand.darkBorder : const Color(0xFFCBD5E1);

    return SafeArea(
      top: false,
      bottom: true,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: borderColor,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: effectiveDark
                  ? Colors.black.withValues(alpha: 0.45)
                  : Brand.forest.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildTab(
              index: 0,
              label: AppLanguage.t('Home'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              iconBuilder: (color) => Icon(
                currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
                size: 22,
                color: color,
              ),
            ),
            _buildTab(
              index: 1,
              label: AppLanguage.t('Cases'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              iconBuilder: (color) => Icon(
                currentIndex == 1 ? Icons.assignment_rounded : Icons.assignment_outlined,
                size: 21,
                color: color,
              ),
            ),
            _buildTab(
              index: 2,
              label: AppLanguage.t('Consult'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              iconBuilder: (color) => StethoscopeIcon(
                color: color,
                size: 21,
                strokeWidth: currentIndex == 2 ? 2.1 : 1.8,
              ),
            ),
            _buildTab(
              index: 3,
              label: AppLanguage.t('Schedule'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              iconBuilder: (color) => Icon(
                currentIndex == 3 ? Icons.calendar_month_rounded : Icons.calendar_month_outlined,
                size: 21,
                color: color,
              ),
            ),
            _buildTab(
              index: 4,
              label: AppLanguage.t('More'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              iconBuilder: (color) => Icon(
                currentIndex == 4 ? Icons.grid_view_rounded : Icons.grid_view_outlined,
                size: 21,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab({
    required int index,
    required String label,
    required Color activeColor,
    required Color inactiveColor,
    required Widget Function(Color color) iconBuilder,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected ? activeColor : inactiveColor;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(index);
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                iconBuilder(color),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: -0.2,
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

