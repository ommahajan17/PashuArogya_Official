import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';

class GoshalaThumbnail extends StatelessWidget {
  const GoshalaThumbnail({
    required this.imageUrl,
    this.width = 80,
    this.height = 80,
    this.borderRadius = 14,
    super.key,
  });

  final String imageUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF86EFAC), Color(0xFF22C55E), Color(0xFF15803D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/dashboard_reference.png',
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.pets_rounded, color: Colors.white, size: 28),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.25)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoshalaBannerImage extends StatelessWidget {
  const GoshalaBannerImage({
    required this.bannerUrl,
    this.height = 180,
    this.borderRadius = 16,
    super.key,
  });

  final String bannerUrl;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: const LinearGradient(
            colors: [Color(0xFFBAE6FD), Color(0xFF86EFAC), Color(0xFF16A34A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/dashboard_reference.png',
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.65),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              right: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Verified Cattle Sanctuary',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dedicated Bovine Shelter & Care',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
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
}

class StepperIndicator extends StatelessWidget {
  const StepperIndicator({
    required this.currentStep,
    this.totalSteps = 3,
    super.key,
  });

  final int currentStep; // 1, 2, or 3
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps * 2 - 1, (index) {
        if (index.isOdd) {
          // Connecting line
          final stepBefore = (index ~/ 2) + 1;
          final isCompleted = currentStep > stepBefore;
          return Container(
            width: 50,
            height: 3,
            color: isCompleted ? Brand.green : (isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
          );
        } else {
          // Circle node
          final stepNum = (index ~/ 2) + 1;
          final isActive = currentStep == stepNum;
          final isPassed = currentStep > stepNum;

          return Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (isActive || isPassed)
                  ? Brand.green
                  : (isDark ? Brand.darkSurface : const Color(0xFFF1F5F9)),
              border: Border.all(
                color: (isActive || isPassed)
                    ? Brand.green
                    : (isDark ? Brand.darkBorder : const Color(0xFFCBD5E1)),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: isPassed
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : Text(
                    '$stepNum',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isActive ? Colors.white : (isDark ? Brand.darkMuted : const Color(0xFF64748B)),
                    ),
                  ),
          );
        }
      }),
    );
  }
}
