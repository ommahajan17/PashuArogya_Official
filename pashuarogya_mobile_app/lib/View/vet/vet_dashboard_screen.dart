import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Model/vet/vet_case_detail_model.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Widgets/app_runtime_states.dart';
import '../animals/animal_profile_screen.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';
import 'vet_case_detail_screen.dart';
import 'vet_more_screen.dart';
import 'vet_notifications_screen.dart';

class VetDashboardScreen extends StatefulWidget {
  const VetDashboardScreen({this.onNavigate, super.key});
  final ValueChanged<int>? onNavigate;

  @override
  State<VetDashboardScreen> createState() => _VetDashboardScreenState();
}

class _VetDashboardScreenState extends State<VetDashboardScreen> {
  String _doctorName = AppState.instance.resolvedDoctorName;
  String _councilReg = '';
  String _councilName = '';
  bool _isRefreshing = false;
  bool _hasLoadError = false;

  final List<_TodayScheduleItem> _todaySchedule = const [];

  @override
  void initState() {
    super.initState();
    VetClinicalCaseRepository.casesNotifier.addListener(
      _onAssignedCasesChanged,
    );
    AppState.instance.addListener(_onAppStateChanged);
    _loadDoctorInfo();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshDashboard();
    });
  }

  @override
  void dispose() {
    VetClinicalCaseRepository.casesNotifier.removeListener(
      _onAssignedCasesChanged,
    );
    AppState.instance.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    final resolved = AppState.instance.resolvedDoctorName;
    if (mounted && resolved != _doctorName) {
      setState(() => _doctorName = resolved);
    }
  }

  void _onAssignedCasesChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _refreshDashboard() async {
    if (mounted) {
      setState(() {
        _isRefreshing = true;
        _hasLoadError = false;
      });
    }
    try {
      await Future.wait([
        _loadDoctorInfo(),
        VetClinicalCaseRepository.refreshCases(),
      ]);
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _hasLoadError = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _hasLoadError = true;
        });
      }
    }
  }

  Future<void> _loadDoctorInfo() async {
    String name = AppState.instance.displayName?.trim() ?? '';
    String regNo = '';
    String council = '';

    try {
      final user = await BackendIdentityRepository().getCurrentUser();
      final userFullName = user['fullName']?.toString().trim() ?? '';
      if (userFullName.isNotEmpty) name = userFullName;
      final profile = await BackendIdentityRepository().getCurrentProfile();
      if (profile != null) {
        regNo = profile['registration_number']?.toString().trim() ?? '';
        council = profile['qualification']?.toString().trim() ?? '';
      }
    } catch (_) {
      // Fall back to already loaded AppState identity fields only.
    }

    if (name.isNotEmpty) {
      name = AppState.formatDoctorName(name);
    } else {
      name = AppState.instance.resolvedDoctorName;
    }
    if (mounted) {
      setState(() {
        _doctorName = name;
        _councilReg = regNo;
        _councilName = council;
      });
    }
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppLanguage.t('Good Morning');
    if (hour < 17) return AppLanguage.t('Good Afternoon');
    return AppLanguage.t('Good Evening');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final assignedCases = VetClinicalCaseRepository.allCases;
    final hasAssignedCases = assignedCases.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      body: SafeArea(
        child: _isRefreshing
            ? const AppLoadingStateView()
            : _hasLoadError
            ? AppErrorStateView(onRetry: _refreshDashboard)
            : RefreshIndicator(
                color: Brand.forest,
                onRefresh: _refreshDashboard,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 90),
                  children: [
                    // 1. Top Bar: Doctor Avatar, Name, Greeting & Notification Bell
                    Row(
                      children: [
                        Tooltip(
                          message: '$_councilName • $_councilReg',
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: isDark
                                ? Brand.darkPale
                                : Brand.pale,
                            child: Icon(
                              Icons.person_rounded,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.forest,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Brand.darkMuted : Brand.muted,
                                ),
                              ),
                              Text(
                                _doctorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _councilReg.isNotEmpty
                                    ? AppLanguage.tr(
                                        en: 'Verified • $_councilReg',
                                        mr: 'सत्यापित • $_councilReg',
                                        hi: 'सत्यापित • $_councilReg',
                                      )
                                    : AppLanguage.tr(
                                        en: 'Verified Practitioner',
                                        mr: 'सत्यापित पशुवैद्यकीय डॉक्टर',
                                        hi: 'सत्यापित पशुचिकित्सक',
                                      ),
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Stack(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.notifications_none_rounded,
                                color: isDark
                                    ? const Color(0xFF86EFAC)
                                    : Brand.forest,
                                size: 26,
                              ),
                              tooltip: 'Notifications',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VetNotificationsScreen(
                                      onNavigate: widget.onNavigate,
                                      doctorName: _doctorName,
                                    ),
                                  ),
                                );
                              },
                            ),
                            Positioned(
                              top: 10,
                              right: 12,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 2. Today at Glance Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.25)
                                : Brand.forest.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLanguage.tr(
                              en: 'Today at Glance',
                              mr: 'आजचा सारांश',
                              hi: 'आज एक नज़र में',
                            ),
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildGlanceTile(
                                number: hasAssignedCases ? '12' : '0',
                                label: AppLanguage.tr(
                                  en: 'New Cases',
                                  mr: 'नवीन प्रकरणे',
                                  hi: 'नए मामले',
                                ),
                                bgColor: isDark
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFFEFF6FF),
                                textColor: const Color(0xFF2563EB),
                                isDark: isDark,
                                onTap: () => widget.onNavigate?.call(1),
                              ),
                              const SizedBox(width: 10),
                              _buildGlanceTile(
                                number: hasAssignedCases ? '5' : '0',
                                label: AppLanguage.tr(
                                  en: 'Follow-ups',
                                  mr: 'पाठपुरावा',
                                  hi: 'फॉलो-अप',
                                ),
                                bgColor: isDark
                                    ? const Color(0xFF14532D)
                                          .withValues(alpha: 0.3)
                                    : const Color(0xFFF0FDF4),
                                textColor: const Color(0xFF16A34A),
                                isDark: isDark,
                                onTap: () => widget.onNavigate?.call(1),
                              ),
                              const SizedBox(width: 10),
                              _buildGlanceTile(
                                number: hasAssignedCases ? '3' : '0',
                                label: AppLanguage.t('Emergency'),
                                bgColor: isDark
                                    ? const Color(0xFF7F1D1D)
                                          .withValues(alpha: 0.3)
                                    : const Color(0xFFFEF2F2),
                                textColor: const Color(0xFFDC2626),
                                isDark: isDark,
                                onTap: () => widget.onNavigate?.call(1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3. 6 Action Service Buttons Grid (2 rows x 3 columns)
                    Row(
                      children: [
                        _buildActionCard(
                          icon: Icons.work_outline_rounded,
                          label: AppLanguage.t('Cases'),
                          isDark: isDark,
                          onTap: () => widget.onNavigate?.call(1),
                        ),
                        const SizedBox(width: 10),
                        _buildActionCard(
                          icon: Icons.support_agent_rounded,
                          label: AppLanguage.tr(
                            en: 'Consultations',
                            mr: 'सल्लामसलत',
                            hi: 'परामर्श',
                          ),
                          isDark: isDark,
                          onTap: () => widget.onNavigate?.call(2),
                        ),
                        const SizedBox(width: 10),
                        _buildActionCard(
                          icon: Icons.calendar_month_outlined,
                          label: AppLanguage.tr(
                            en: 'Calendar',
                            mr: 'कॅलेंडर',
                            hi: 'कैलेंडर',
                          ),
                          isDark: isDark,
                          onTap: () => widget.onNavigate?.call(3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildActionCard(
                          icon: Icons.fact_check_outlined,
                          label: AppLanguage.tr(
                            en: 'Treatment Plans',
                            mr: 'उपचार योजना',
                            hi: 'उपचार योजनाएं',
                          ),
                          isDark: isDark,
                          onTap: () =>
                              _showTreatmentPlansModal(context, isDark),
                        ),
                        const SizedBox(width: 10),
                        _buildActionCard(
                          icon: Icons.bar_chart_rounded,
                          label: AppLanguage.t('Reports'),
                          isDark: isDark,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    VetReportsDetailView(isDark: isDark),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _buildActionCard(
                          icon: Icons.menu_book_outlined,
                          label: AppLanguage.t('Resources'),
                          isDark: isDark,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    VetResourcesDetailView(isDark: isDark),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // 4. Today's Schedule Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppLanguage.t('Today\'s Schedule'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => widget.onNavigate?.call(3),
                          child: Text(
                            AppLanguage.tr(
                              en: 'View Calendar →',
                              mr: 'कॅलेंडर पहा →',
                              hi: 'कैलेंडर देखें →',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (_todaySchedule.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_available_rounded,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                AppLanguage.tr(
                                  en: 'No appointments scheduled for today.',
                                  mr: 'आजसाठी कोणतीही भेट निश्चित नाही.',
                                  hi: 'आज के लिए कोई अपॉइंटमेंट निर्धारित नहीं है।',
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark ? Brand.darkMuted : Brand.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._todaySchedule.map(
                        (slot) => _buildScheduleCard(context, slot, isDark),
                      ),
                    const SizedBox(height: 20),

                    // 5. Recent Cases & Smart Handoffs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Recent Cases & Smart Handoffs',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => widget.onNavigate?.call(1),
                          child: Text(
                            'All Cases →',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (!hasAssignedCases)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        child: const AppEmptyCasesStateView(compact: true),
                      )
                    else
                      ...assignedCases.take(5).map((c) {
                        final risk = c.triage.toUpperCase();
                        final color = risk.contains('EMERG') || risk.contains('HIGH')
                            ? Colors.redAccent
                            : risk.contains('MOD')
                            ? Brand.amber
                            : Brand.green;
                        return _buildCaseItemCard(
                          context,
                          _VetCaseItem(
                            id: c.id,
                            animal: '${c.animalName} (${c.species})',
                            farmer: c.location.farmerName,
                            triage: c.triage,
                            symptoms: c.farmerDescription,
                            time: c.reportedTime,
                            color: color,
                          ),
                          isDark,
                        );
                      }),
                    const SizedBox(height: 20),

                    // 6. Livestock Patient Records
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Livestock Patient Records',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Brand.darkPale
                                : Brand.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Doctor Mode',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    ListenableBuilder(
                      listenable: AnimalsController(),
                      builder: (context, _) {
                        final animals = AnimalsController().animals;
                        if (animals.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? Brand.darkBorder : Brand.border,
                              ),
                            ),
                            child: Text(
                              'No animals registered yet by farmers.',
                              style: TextStyle(
                                color: isDark ? Brand.darkMuted : Brand.muted,
                                fontSize: 13,
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: animals.map((a) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark ? Brand.darkCard : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? Brand.darkBorder
                                      : Brand.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Brand.darkPale
                                          : Brand.pale,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.pets_rounded,
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : Brand.green,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${a.name} (${a.breed})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15,
                                            color: isDark
                                                ? Colors.white
                                                : Brand.forest,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${a.species} • Tag: ${a.tagNumber ?? a.id} • Status: ${a.status}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: isDark
                                                ? Brand.darkMuted
                                                : Brand.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AnimalProfileScreen(
                                            animal: a,
                                            isDoctorView: true,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.medical_services_rounded,
                                      size: 14,
                                    ),
                                    label: const Text('Examine'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDark
                                          ? const Color(0xFF15803D)
                                          : Brand.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildGlanceTile({
    required String number,
    required String label,
    required Color bgColor,
    required Color textColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                number,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.2)
                      : Brand.forest.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 26,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.forest,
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

  Widget _buildScheduleCard(
    BuildContext context,
    _TodayScheduleItem slot,
    bool isDark,
  ) {
    final farmerOnly = slot.farmer.split('(').first.trim();
    final location = FarmerLocationDirectory.resolve(
      farmerName: farmerOnly,
      village: slot.farmer,
      animalSummary: slot.animalTitle,
      scheduleTime: slot.time,
      visitType: slot.consultType,
      accentColor: slot.color,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FarmerLocationMapScreen(location: location),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: slot.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(slot.icon, color: slot.color, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  slot.time,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slot.animalTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      Text(
                        '${slot.consultType} • ${slot.farmer}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.directions_rounded,
                  size: 18,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCaseItemCard(BuildContext context, _VetCaseItem c, bool isDark) {
    final farmerOnly = c.farmer.split('(').first.trim();
    final location = FarmerLocationDirectory.resolve(
      farmerName: farmerOnly,
      village: c.farmer,
      animalSummary: c.animal,
      caseId: c.id,
      accentColor: c.color,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  c.animal,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  c.triage,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: c.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Farmer: ${c.farmer} • ${c.time}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FarmerLocationMapScreen(location: location),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Brand.darkPale
                        : Brand.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_rounded,
                        size: 13,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Route',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'AI Handoff Summary: ${c.symptoms}',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final detail = VetClinicalCaseRepository.findByIdOrFallback(
                      c.id,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VetCaseDetailScreen(
                          caseData: detail,
                          doctorName: _doctorName,
                          onNavigateTab: widget.onNavigate,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : Brand.forest,
                    side: BorderSide(
                      color: isDark ? Brand.darkBorder : Brand.border,
                    ),
                  ),
                  child: const Text('Review Handoff'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConsultationScreen(
                          doctorName: _doctorName,
                          animalName: c.animal,
                          farmerLocation: location,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF15803D)
                        : Brand.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Start Call'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showTreatmentPlansModal(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Active Clinical Treatment Plans',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            const SizedBox(height: 12),
            if (VetClinicalCaseRepository.allCases.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No active assigned cases with treatment plans yet.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
              )
            else
              ...VetClinicalCaseRepository.allCases.take(4).map(
                (c) => _buildPlanItem(
                  '${c.animalName} (${c.species})',
                  'Case ${c.tag} • ${c.caseStatus}',
                  c.farmerDescription,
                  isDark,
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onNavigate?.call(1);
                },
                icon: const Icon(Icons.assignment_rounded, size: 16),
                label: const Text('Open Assigned Cases'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanItem(
    String animal,
    String course,
    String meds,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            animal,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          Text(
            course,
            style: TextStyle(
              fontSize: 11.5,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Rx: $meds',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _VetCaseItem {
  const _VetCaseItem({
    required this.id,
    required this.animal,
    required this.farmer,
    required this.triage,
    required this.symptoms,
    required this.time,
    required this.color,
  });

  final String id, animal, farmer, triage, symptoms, time;
  final Color color;
}

class _TodayScheduleItem {
  const _TodayScheduleItem({
    required this.time,
    required this.animalTitle,
    required this.consultType,
    required this.farmer,
    required this.icon,
    required this.color,
  });

  final String time, animalTitle, consultType, farmer;
  final IconData icon;
  final Color color;
}
