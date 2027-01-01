import 'package:material_ui/material_ui.dart';

import '../../Controller/app/app_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({required this.controller, super.key});
  final AppController controller;

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _selected = UserRole.farmer;

  static const List<UserRole> _availableRoles = [
    UserRole.farmer,
    UserRole.veterinarian,
    UserRole.goshala,
  ];

  IconData _iconFor(UserRole role) => switch (role) {
    UserRole.farmer => Icons.agriculture_rounded,
    UserRole.veterinarian => Icons.medical_services_rounded,
    UserRole.goshala => Icons.home_work_rounded,
    UserRole.medicalStore => Icons.local_pharmacy_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Brand.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 44,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Large Prominent Brand Logo
                      Center(
                        child: Hero(
                          tag: 'app_brand_logo',
                          child: Container(
                            width: 110,
                            height: 110,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Brand.pale,
                              shape: BoxShape.circle,
                              border: Border.all(color: Brand.green.withValues(alpha: 0.2), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Brand.forest.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/pashuarogya_logo.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Title
                      const Center(
                        child: Text(
                          'Choose Your Role',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: Brand.forest,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Center(
                        child: Text(
                          'Select how you want to use PashuArogya',
                          style: TextStyle(
                            fontSize: 14,
                            color: Brand.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Role Cards
                      ..._availableRoles.map((role) {
                        final isSelected = _selected == role;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: InkWell(
                            onTap: () => setState(() => _selected = role),
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isSelected ? Brand.pale : Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isSelected ? Brand.green : Brand.border,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? Brand.green.withValues(alpha: 0.12)
                                        : Brand.forest.withValues(alpha: 0.04),
                                    blurRadius: isSelected ? 12 : 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: isSelected ? Brand.green : Brand.cream,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      _iconFor(role),
                                      color: isSelected ? Colors.white : Brand.forest,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          role.label,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: isSelected ? Brand.forest : Brand.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          role.description,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Brand.muted,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked_rounded
                                        : Icons.radio_button_off_rounded,
                                    color: isSelected ? Brand.green : Brand.muted,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const Spacer(),
                      const SizedBox(height: 16),

                      // Continue Button
                      ElevatedButton(
                        onPressed: () => widget.controller.chooseRole(_selected),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shadowColor: Brand.green.withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
