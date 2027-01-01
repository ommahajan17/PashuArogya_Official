import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

/// Persistent floating oval/pill bottom navigation bar for Farmers, Goshalas,
/// and Medical Store portals.
///
/// Mirrors the exact geometry, border radius (`32`), border, shadow, and icon/label
/// typography of [VetBottomNavBar] so both portals share a crisp stadium-shaped
/// floating navigation capsule without Material 3 [NavigationBar] top SafeArea bloat.
class FarmerBottomNavBar extends StatelessWidget {
  const FarmerBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    this.isDark = false,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  Color get effectiveBackgroundColor => isDark ? Brand.darkSurface : Colors.white;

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
        key: const Key('farmer_oval_bottom_nav_bar'),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
              icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
              iconSize: 22,
            ),
            _buildTab(
              index: 1,
              label: AppLanguage.t('Animals'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              icon: currentIndex == 1 ? Icons.pets_rounded : Icons.pets_outlined,
            ),
            _buildTab(
              index: 2,
              label: AppLanguage.t('AI Check'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              icon: currentIndex == 2
                  ? Icons.health_and_safety_rounded
                  : Icons.health_and_safety_outlined,
            ),
            _buildTab(
              index: 3,
              label: AppLanguage.t('Store'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              icon: currentIndex == 3
                  ? Icons.local_pharmacy_rounded
                  : Icons.local_pharmacy_outlined,
            ),
            _buildTab(
              index: 4,
              label: AppLanguage.t('Profile'),
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              icon: currentIndex == 4
                  ? Icons.person_rounded
                  : Icons.person_outline_rounded,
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
    required IconData icon,
    double iconSize = 21,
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
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: color),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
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
