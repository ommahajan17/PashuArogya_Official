import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

/// Floating Glassmorphic 2x2 "More" Menu Popup matching the exact video UI specification
/// Adapts seamlessly to Light and Dark themes
class VetMorePopupMenu extends StatefulWidget {
  const VetMorePopupMenu({
    required this.onSelectProfile,
    required this.onSelectReports,
    required this.onSelectResources,
    required this.onSelectSettings,
    required this.onDismiss,
    this.bottomOffset = 10,
    this.rightOffset = 16,
    this.isDark = false,
    super.key,
  });

  final VoidCallback onSelectProfile;
  final VoidCallback onSelectReports;
  final VoidCallback onSelectResources;
  final VoidCallback onSelectSettings;
  final VoidCallback onDismiss;
  final double bottomOffset;
  final double rightOffset;
  final bool isDark;

  @override
  State<VetMorePopupMenu> createState() => _VetMorePopupMenuState();
}

class _VetMorePopupMenuState extends State<VetMorePopupMenu> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSelect(int index, VoidCallback action) async {
    HapticFeedback.selectionClick();
    setState(() => _hoveredIndex = index);
    await Future.delayed(const Duration(milliseconds: 140));
    if (mounted) {
      await _controller.reverse();
      action();
    }
  }

  void _dismiss() async {
    await _controller.reverse();
    if (mounted) {
      widget.onDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDark = widget.isDark || Brand.isDark(context) || Theme.of(context).brightness == Brightness.dark;

    // Light / Dark Theme Tokens
    final cardBgColor = effectiveDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.96)
        : Colors.white.withValues(alpha: 0.98);

    final cardBorderColor = effectiveDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFFCBD5E1);

    final cardShadow = effectiveDark
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ]
        : [
            BoxShadow(
              color: Brand.forest.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, 8),
            ),
          ];

    final dividerColor = effectiveDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.08);

    final labelColor = effectiveDark ? Colors.white : Brand.forest;

    return Stack(
      children: [
        // 1. Transparent dismiss barrier to tap outside and dismiss
        GestureDetector(
          onTap: _dismiss,
          behavior: HitTestBehavior.opaque,
          child: Container(
            color: effectiveDark
                ? Colors.black.withValues(alpha: 0.28)
                : Colors.black.withValues(alpha: 0.12),
            width: double.infinity,
            height: double.infinity,
          ),
        ),

        // 2. Floating 2x2 Popup Card anchored right above the "More" bottom nav tab
        Positioned(
          bottom: widget.bottomOffset, // Sits directly above the floating bottom navigation bar
          right: widget.rightOffset,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                alignment: Alignment.bottomRight,
                child: Opacity(
                  opacity: _fadeAnimation.value.clamp(0.0, 1.0),
                  child: child,
                ),
              );
            },
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 290,
                height: 205,
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: cardBorderColor,
                    width: 1.2,
                  ),
                  boxShadow: cardShadow,
                ),
                child: Stack(
                  children: [
                    // Subtle cross dividers (horizontal and vertical lines)
                    Center(
                      child: Container(
                        height: 1,
                        color: dividerColor,
                      ),
                    ),
                    Center(
                      child: Container(
                        width: 1,
                        color: dividerColor,
                      ),
                    ),

                    // 2x2 Grid of 4 Interactive Cells
                    Column(
                      children: [
                        // Row 1: Profile (0) & Reports (1)
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildCell(
                                  index: 0,
                                  label: AppLanguage.t('Profile'),
                                  labelColor: labelColor,
                                  isDark: effectiveDark,
                                  iconWidget: _buildProfileIcon(effectiveDark),
                                  onTap: () => _handleSelect(0, widget.onSelectProfile),
                                ),
                              ),
                              Expanded(
                                child: _buildCell(
                                  index: 1,
                                  label: AppLanguage.t('Reports'),
                                  labelColor: labelColor,
                                  isDark: effectiveDark,
                                  iconWidget: _buildReportsIcon(effectiveDark),
                                  onTap: () => _handleSelect(1, widget.onSelectReports),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Row 2: Resources (2) & Settings (3)
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildCell(
                                  index: 2,
                                  label: AppLanguage.t('Resources'),
                                  labelColor: labelColor,
                                  isDark: effectiveDark,
                                  iconWidget: _buildResourcesIcon(effectiveDark),
                                  onTap: () => _handleSelect(2, widget.onSelectResources),
                                ),
                              ),
                              Expanded(
                                child: _buildCell(
                                  index: 3,
                                  label: AppLanguage.t('Settings'),
                                  labelColor: labelColor,
                                  isDark: effectiveDark,
                                  iconWidget: _buildSettingsIcon(effectiveDark),
                                  onTap: () => _handleSelect(3, widget.onSelectSettings),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCell({
    required int index,
    required String label,
    required Color labelColor,
    required bool isDark,
    required Widget iconWidget,
    required VoidCallback onTap,
  }) {
    final isSelected = _hoveredIndex == index;

    final selectedBgColor = isDark
        ? const Color(0xFF86EFAC).withValues(alpha: 0.15)
        : Brand.green.withValues(alpha: 0.12);

    final selectedBorderColor = isDark
        ? const Color(0xFF86EFAC)
        : Brand.forest;

    final selectedShadow = isDark
        ? [
            BoxShadow(
              color: const Color(0xFF86EFAC).withValues(alpha: 0.35),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ]
        : [
            BoxShadow(
              color: Brand.forest.withValues(alpha: 0.22),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ];

    return Padding(
      padding: const EdgeInsets.all(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: Brand.green.withValues(alpha: 0.2),
        highlightColor: Brand.green.withValues(alpha: 0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: isSelected ? selectedBgColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? selectedBorderColor : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: isSelected ? selectedShadow : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWidget,
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: labelColor,
                  fontSize: 13.5,
                  fontWeight: isDark ? FontWeight.w700 : FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileIcon(bool isDark) {
    if (isDark) {
      return Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFF86EFAC),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(
            Icons.person_rounded,
            size: 22,
            color: Color(0xFF1E293B),
          ),
        ),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Brand.pale,
        shape: BoxShape.circle,
        border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
      ),
      child: const Center(
        child: Icon(
          Icons.person_rounded,
          size: 22,
          color: Brand.forest,
        ),
      ),
    );
  }

  Widget _buildReportsIcon(bool isDark) {
    final iconColor = isDark ? const Color(0xFF86EFAC) : Brand.forest;
    final dotBg = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.folder_open_rounded,
          size: 32,
          color: iconColor,
        ),
        Positioned(
          bottom: 3,
          child: Icon(
            Icons.bar_chart_rounded,
            size: 15,
            color: iconColor,
          ),
        ),
        Positioned(
          right: -3,
          bottom: -1,
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: dotBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.access_time_filled_rounded,
              size: 11,
              color: iconColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResourcesIcon(bool isDark) {
    return Icon(
      Icons.menu_book_rounded,
      size: 30,
      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
    );
  }

  Widget _buildSettingsIcon(bool isDark) {
    return Icon(
      Icons.settings_rounded,
      size: 30,
      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
    );
  }
}
