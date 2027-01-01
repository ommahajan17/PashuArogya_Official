import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_daily_care_model.dart';
import '../../Model/vet/vet_chat_models.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Model/vet/vet_prescription_model.dart';
import '../../Services/prescription_storage_service.dart';
import '../animals/animal_profile_screen.dart';
import '../health/health_timeline_screen.dart';
import 'goshala_vet_consultation_screen.dart';

/// Structured doctor-issued prescription entry (current or historical).
class GoshalaDoctorRxRecord {
  const GoshalaDoctorRxRecord({
    required this.prescription,
    required this.isCurrent,
    required this.dateLabel,
    required this.planStatusLabel,
    required this.completedDays,
    required this.totalDays,
    required this.followUpDate,
  });

  final VetPrescription prescription;
  final bool isCurrent;
  final String dateLabel;
  final String planStatusLabel;
  final int completedDays;
  final int totalDays;
  final String followUpDate;
}

/// Goshala Animal Hub Screen matching Image 1:
/// Shown immediately when a Goshala owner clicks on any animal in My Animals.
/// Features:
/// - Top segmented 3-tab bar: Health | Treatment | History
/// - 4 clinical cards on Health tab:
///   1. AI Health Check (Image, Video, Symptoms, Voice + mandatory update record)
///   2. Veterinary Consultation (Doctor directory w/ Nearest filter -> Vet Profile)
///   3. Prescription (All current & historical doctor-issued prescriptions)
///   4. Treatment Plan (Doctor-prescribed treatment plan only)
/// - Full-width bottom "View Full Record" green button -> AnimalProfileScreen (Image 3)
class GoshalaAnimalHubScreen extends StatefulWidget {
  const GoshalaAnimalHubScreen({required this.animal, this.state, super.key});

  final Animal animal;
  final AppState? state;

  @override
  State<GoshalaAnimalHubScreen> createState() => _GoshalaAnimalHubScreenState();
}

class _GoshalaAnimalHubScreenState extends State<GoshalaAnimalHubScreen> {
  static const List<String> _tabs = ['Health', 'Treatment', 'History'];

  final AnimalsController _controller = AnimalsController();
  int _selectedTabIndex = 0;

  String _latestConsultationLabel = '13 Jan 2024';

  Animal get _activeAnimal =>
      _controller.findById(widget.animal.id) ?? widget.animal;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onDataUpdated);
    VetChatService.instance.addListener(_onDataUpdated);
    GoshalaDailyCareRepository.instance.addListener(_onDataUpdated);
  }

  @override
  void dispose() {
    _controller.removeListener(_onDataUpdated);
    VetChatService.instance.removeListener(_onDataUpdated);
    GoshalaDailyCareRepository.instance.removeListener(_onDataUpdated);
    super.dispose();
  }

  void _onDataUpdated() {
    if (mounted) setState(() {});
  }

  /// Resolves all doctor-issued prescriptions (live chat E-Prescriptions +
  /// animal.vetRecords + current & past doctor Rx history) for this animal.
  List<GoshalaDoctorRxRecord> _doctorPrescriptionsFor(Animal animal) {
    final results = <GoshalaDoctorRxRecord>[];
    final seenIds = <String>{};

    // 1. Live E-Prescriptions sent by any doctor in VetChatService for this animal
    for (final doc in VetDoctorRegistry.instance.doctors) {
      final msgs = VetChatService.instance.getMessages(doc.id);
      for (final msg in msgs.reversed) {
        final rx = msg.prescription;
        if (rx == null || seenIds.contains(rx.id)) continue;
        if (rx.animalName.trim().toLowerCase() ==
            animal.name.trim().toLowerCase()) {
          seenIds.add(rx.id);
          results.add(
            GoshalaDoctorRxRecord(
              prescription: rx,
              isCurrent: true,
              dateLabel: _formatShortDate(rx.createdAt),
              planStatusLabel: 'Ongoing • Day 1/7',
              completedDays: 1,
              totalDays: 7,
              followUpDate: 'In 7 days',
            ),
          );
        }
      }
    }

    // 2. Doctor-verified records already attached to animal.vetRecords
    for (final vr in animal.vetRecords) {
      if (seenIds.contains(vr.id)) continue;
      seenIds.add(vr.id);
      results.add(
        GoshalaDoctorRxRecord(
          prescription: VetPrescription(
            id: vr.id,
            caseId: 'CASE-${animal.id}',
            doctorId: 'VET-1029',
            doctorName: vr.doctorName,
            doctorQualification: vr.doctorRegNo != null
                ? 'B.V.Sc & A.H • ${vr.doctorRegNo}'
                : 'B.V.Sc & A.H • VCI Verified',
            animalName: animal.name,
            animalSpecies: animal.species,
            animalTag: animal.tagNumber ?? animal.id,
            farmerName: widget.state?.resolvedUserName ?? 'Goshala Shelter',
            condition: vr.diagnosis,
            medications: [
              VetMedicationItem(
                name: vr.treatment,
                dosage: 'As prescribed by doctor',
                duration: '5–7 days',
                instructions: vr.notes ?? 'Follow veterinary schedule strictly',
              ),
            ],
            notes: [
              if (vr.symptoms.isNotEmpty) 'Observed symptoms: ${vr.symptoms}',
              if (vr.notes != null && vr.notes!.isNotEmpty) vr.notes!,
            ],
            treatmentSteps: [
              VetTreatmentStep(
                phase: 'Days 1–3',
                title: 'Doctor Prescribed Clinical Therapy',
                details: vr.treatment,
              ),
              VetTreatmentStep(
                phase: 'Days 4–7',
                title: 'Recovery Monitoring & Vet Review',
                details: vr.followUpDate != null
                    ? 'Next doctor review scheduled on ${vr.followUpDate}.'
                    : 'Monitor appetite, temperature, and lesion/wound healing.',
              ),
            ],
            createdAt: DateTime.now(),
          ),
          isCurrent: results.isEmpty,
          dateLabel: vr.date,
          planStatusLabel: results.isEmpty ? 'Ongoing • Day 3/7' : 'Completed',
          completedDays: results.isEmpty ? 3 : 7,
          totalDays: 7,
          followUpDate: vr.followUpDate ?? 'In 4 days',
        ),
      );
    }

    // Only real doctor-issued prescriptions are displayed (no hardcoded seeds).
    return results;
  }

  static String _formatShortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> _openAiHealthCheck() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaAnimalAiHealthCheckScreen(animal: _activeAnimal),
      ),
    );
  }

  Future<void> _openVetConsultationDirectory() async {
    final booked = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GoshalaVetDirectoryScreen(animal: _activeAnimal, caseSummary: ''),
      ),
    );
    if (booked != null && mounted) {
      setState(() => _latestConsultationLabel = booked);
    }
  }

  void _openPrescriptions(List<GoshalaDoctorRxRecord> rxList) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaAnimalPrescriptionsScreen(
          animal: _activeAnimal,
          prescriptions: rxList,
        ),
      ),
    );
  }

  void _openTreatmentPlan(List<GoshalaDoctorRxRecord> rxList) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaAnimalTreatmentPlanScreen(
          animal: _activeAnimal,
          plans: rxList,
        ),
      ),
    );
  }

  void _openFullRecord() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AnimalProfileScreen(animal: _activeAnimal, isGoshalaView: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final animal = _activeAnimal;
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final rxList = _doctorPrescriptionsFor(animal);
    final latestRx = rxList.first;
    final latestMedSummary = latestRx.prescription.medications.isNotEmpty
        ? '${latestRx.prescription.medications.first.name} (${latestRx.prescription.medications.first.duration})'
        : 'Doctor E-Prescription';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              animal.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            Text(
              '${animal.species} • ${animal.age}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      animal.status.toLowerCase().contains('treatment') ||
                          animal.status.toLowerCase().contains('attention')
                      ? const Color(0xFFDC2626).withValues(alpha: 0.12)
                      : const Color(0xFF15803D).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  animal.status,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color:
                        animal.status.toLowerCase().contains('treatment') ||
                            animal.status.toLowerCase().contains('attention')
                        ? (isDark
                              ? const Color(0xFFF87171)
                              : const Color(0xFFDC2626))
                        : (isDark
                              ? const Color(0xFF86EFAC)
                              : const Color(0xFF15803D)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Top 3-Tab Segmented Pill Bar matching Image 1: Health | Treatment | History
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Container(
                key: const Key('goshala_animal_hub_tabs'),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFF2F5F2),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < _tabs.length; i++)
                      Expanded(
                        child: Material(
                          color: _selectedTabIndex == i
                              ? (isDark
                                    ? const Color(0xFF15803D)
                                    : Brand.forest)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => setState(() => _selectedTabIndex = i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Center(
                                child: Text(
                                  _tabs[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: _selectedTabIndex == i
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: _selectedTabIndex == i
                                        ? Colors.white
                                        : (isDark
                                              ? const Color(0xFFCBD5E1)
                                              : const Color(0xFF1F2937)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Tab Body
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildHealthTab(
                      isDark: isDark,
                      cardBg: cardBg,
                      border: border,
                      titleColor: titleColor,
                      muted: muted,
                      rxList: rxList,
                      latestMedSummary: latestMedSummary,
                      latestPlanLabel: latestRx.planStatusLabel,
                    )
                  : _selectedTabIndex == 1
                  ? _buildTreatmentTab(
                      isDark: isDark,
                      cardBg: cardBg,
                      border: border,
                      titleColor: titleColor,
                      muted: muted,
                      rxList: rxList,
                    )
                  : _buildHistoryTab(
                      animal: animal,
                      isDark: isDark,
                      cardBg: cardBg,
                      border: border,
                      titleColor: titleColor,
                      muted: muted,
                      rxList: rxList,
                    ),
            ),

            // Bottom Full-Width Green "View Full Record" Button matching Image 1
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const Key('goshala_hub_view_full_record_btn'),
                  onPressed: _openFullRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: Brand.forest.withValues(alpha: 0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'View Full Record',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTab({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required List<GoshalaDoctorRxRecord> rxList,
    required String latestMedSummary,
    required String latestPlanLabel,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        // 1. AI Health Check Card
        _HubActionCard(
          key: const Key('goshala_hub_ai_health_check'),
          icon: Icons.fact_check_outlined,
          iconBg: isDark ? const Color(0xFF102A1E) : const Color(0xFFE7F9EC),
          iconColor: isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
          title: 'AI Health Check',
          subtitle: 'Backend AI service not configured',
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          onTap: _openAiHealthCheck,
        ),
        const SizedBox(height: 12),

        // 2. Veterinary Consultation Card
        _HubActionCard(
          key: const Key('goshala_hub_vet_consultation'),
          icon: Icons.assignment_ind_outlined,
          iconBg: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          iconColor: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E3A34),
          title: 'Veterinary Consultation',
          subtitle: _latestConsultationLabel,
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          onTap: _openVetConsultationDirectory,
        ),
        const SizedBox(height: 12),

        // 3. Prescription Card
        _HubActionCard(
          key: const Key('goshala_hub_prescription'),
          icon: Icons.medication_outlined,
          iconBg: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          iconColor: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E3A34),
          title: 'Prescription',
          subtitle: latestMedSummary,
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          onTap: () => _openPrescriptions(rxList),
        ),
        const SizedBox(height: 12),

        // 4. Treatment Plan Card
        _HubActionCard(
          key: const Key('goshala_hub_treatment_plan'),
          icon: Icons.medical_services_outlined,
          iconBg: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          iconColor: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E3A34),
          title: 'Treatment Plan',
          subtitle: latestPlanLabel,
          cardBg: cardBg,
          border: border,
          titleColor: titleColor,
          muted: muted,
          onTap: () => _openTreatmentPlan(rxList),
        ),
      ],
    );
  }

  Widget _buildTreatmentTab({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required List<GoshalaDoctorRxRecord> rxList,
  }) {
    final activePlan = rxList.first;
    final progress = (activePlan.completedDays / activePlan.totalDays).clamp(
      0.0,
      1.0,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        // Doctor Prescribed Only Lock Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkPale : const Color(0xFFEAFBF0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Brand.green.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                size: 17,
                color: Brand.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Doctor Prescribed Plan Only • Issued by ${activePlan.prescription.doctorName}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Active Treatment Plan Summary
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      activePlan.prescription.condition,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Brand.green.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      activePlan.planStatusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${activePlan.prescription.doctorName} • ${activePlan.prescription.doctorQualification}',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: isDark
                      ? Brand.darkBorder
                      : Brand.green.withValues(alpha: 0.14),
                  color: const Color(0xFF15803D),
                ),
              ),
              const SizedBox(height: 12),
              ...activePlan.prescription.treatmentSteps.map(
                (step) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Brand.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          step.phase,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.forest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            Text(
                              step.details,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _openPrescriptions(rxList),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFF86EFAC)
                            : Brand.forest,
                        side: BorderSide(color: border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'All Prescriptions',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _openTreatmentPlan(rxList),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFF86EFAC)
                            : Brand.forest,
                        side: BorderSide(color: border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Full Plan Details',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryTab({
    required Animal animal,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
    required List<GoshalaDoctorRxRecord> rxList,
  }) {
    final activities = animal.activities;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Medical & Health History (View Only)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HealthTimelineScreen(animal: animal),
                  ),
                );
              },
              child: const Text(
                'Timeline',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...rxList.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Brand.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.medication_outlined,
                    size: 20,
                    color: Brand.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Doctor Rx: ${r.prescription.condition}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      Text(
                        '${r.prescription.doctorName} • ${r.dateLabel}',
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ...activities.map(
          (act) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    act.type == ActivityType.ai
                        ? Icons.auto_awesome_rounded
                        : Icons.health_and_safety_outlined,
                    size: 20,
                    color: const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        act.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${act.date} • ${act.status}',
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HubActionCard extends StatelessWidget {
  const _HubActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.cardBg,
    required this.border,
    required this.titleColor,
    required this.muted,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Color cardBg;
  final Color border;
  final Color titleColor;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      elevation: 0.8,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 26, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: muted.withValues(alpha: 0.65),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 1. MULTIMODAL AI HEALTH CHECK SCREEN (Image, Video, Symptoms, Voice + Update)
// =============================================================================

class GoshalaAnimalAiHealthCheckScreen extends StatefulWidget {
  const GoshalaAnimalAiHealthCheckScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<GoshalaAnimalAiHealthCheckScreen> createState() =>
      _GoshalaAnimalAiHealthCheckScreenState();
}

class _GoshalaAnimalAiHealthCheckScreenState
    extends State<GoshalaAnimalAiHealthCheckScreen> {
  static const Map<String, List<String>> _symptomGroups = {
    'General condition': [
      'Reduced Appetite',
      'High Fever',
      'Lethargy / Weakness',
    ],
    'Respiratory & digestive': ['Cough / Nasal Discharge', 'Diarrhea'],
    'Skin, limbs & movement': [
      'Swelling in Limbs',
      'Difficulty Walking / Lameness',
      'Skin Nodules / Lesions',
    ],
    'Production': ['Low Milk Yield'],
  };

  static const Color _photoColor = Color(0xFF059669);
  static const Color _videoColor = Color(0xFF4F46E5);
  static const Color _voiceColor = Color(0xFFD97706);
  static const Color _symptomColor = Color(0xFFE11D48);

  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final AnimalsController _animalsController = AnimalsController();
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _voiceCtrl = TextEditingController();

  late String _selectedAnimalId;

  String? _imagePath;
  String? _videoName;
  String? _caretakerObservation;
  final Set<String> _selectedSymptoms = {};

  @override
  void initState() {
    super.initState();
    _selectedAnimalId = widget.animal.id;
    _animalsController.addListener(_onAnimalsChanged);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onAnimalsChanged);
    _scrollCtrl.dispose();
    _voiceCtrl.dispose();
    super.dispose();
  }

  void _onAnimalsChanged() {
    if (mounted) setState(() {});
  }

  Animal get _currentAnimal =>
      _animalsController.findById(_selectedAnimalId) ?? widget.animal;

  int get _inputCount => [
    _imagePath != null,
    _videoName != null,
    _caretakerObservation != null,
    _selectedSymptoms.isNotEmpty,
  ].where((ready) => ready).length;

  String get _inputStatusLabel {
    switch (_inputCount) {
      case 0:
        return 'Add at least one input to begin the assessment';
      case 1:
        return 'Input count only; no clinical analysis has been performed';
      case 2:
        return 'Input count only; no clinical analysis has been performed';
      case 3:
        return 'Input count only; no clinical analysis has been performed';
      default:
        return 'Input count only; no clinical analysis has been performed';
    }
  }

  void _showCompactMessage(String text, {Color? bg}) {
    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: bg ?? Brand.forest,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 80);
      if (picked != null && mounted) {
        setState(() => _imagePath = picked.path);
        _showCompactMessage(
          'Photo added locally; it has not been uploaded or analyzed.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showCompactMessage('Unable to access camera/gallery on this device.');
      }
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    try {
      final picked = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 15),
      );
      if (picked != null && mounted) {
        setState(() {
          _videoName = picked.name.isNotEmpty ? picked.name : 'gait_clip.mp4';
        });
        _showCompactMessage(
          'Video added locally; it has not been uploaded or analyzed.',
        );
      }
    } catch (_) {
      if (mounted) {
        _showCompactMessage('Unable to access video recorder on this device.');
      }
    }
  }

  void _openPhotoOptions(bool isDark) {
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Diagnostic Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Capture visible skin lesions, wounds, udder or swelling clearly.',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: border),
                ),
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: _photoColor,
                ),
                title: Text(
                  'Take Photo with Camera',
                  style: TextStyle(fontWeight: FontWeight.w800, color: heading),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: border),
                ),
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: _photoColor,
                ),
                title: Text(
                  'Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w800, color: heading),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openVideoOptions(bool isDark) {
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Movement / Gait Video',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Record a short 10–15 second clip of walking gait, posture or activity.',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: border),
                ),
                leading: const Icon(Icons.videocam_rounded, color: _videoColor),
                title: Text(
                  'Record Video (up to 15s)',
                  style: TextStyle(fontWeight: FontWeight.w800, color: heading),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickVideo(ImageSource.camera);
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: border),
                ),
                leading: const Icon(
                  Icons.video_library_rounded,
                  color: _videoColor,
                ),
                title: Text(
                  'Choose Video from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w800, color: heading),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickVideo(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openVoiceSheet(bool isDark) {
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
    final softFill = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F3);
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _voiceColor.withValues(alpha: isDark ? 0.2 : 0.1),
                  ),
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _voiceColor,
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Describe the symptoms',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: heading,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Voice recognition is not configured. Enter an observation manually; symptoms will not be inferred.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: muted, height: 1.4),
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('goshala_ai_voice_transcript_field'),
                  controller: _voiceCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Caretaker observation',
                    hintText:
                        'e.g. "${_currentAnimal.name} is not eating fodder and seems lethargic"',
                    filled: true,
                    fillColor: softFill,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    key: const Key('goshala_ai_voice_confirm_btn'),
                    onPressed: () {
                      final observation = _voiceCtrl.text.trim();
                      if (observation.isEmpty) {
                        _showCompactMessage('Enter an observation first.');
                        return;
                      }
                      setState(() => _caretakerObservation = observation);
                      Navigator.pop(ctx);
                      _showCompactMessage(
                        'Observation saved locally; it has not been submitted.',
                      );
                    },
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text(
                      'Save Observation',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Brand.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  void _openSymptomPicker(bool isDark) {
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final body = isDark ? const Color(0xFFCBD5E1) : Brand.ink;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
    final softFill = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F3);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.84,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select symptoms',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: heading,
                          ),
                        ),
                      ),
                      if (_selectedSymptoms.isNotEmpty)
                        _aiTag(
                          '${_selectedSymptoms.length} selected',
                          _symptomColor,
                          isDark,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose everything observed for ${_currentAnimal.name} in the last 48 hours.',
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _symptomGroups.entries.map((group) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.key.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: group.value.map((s) {
                                    final has = _selectedSymptoms.contains(s);
                                    return FilterChip(
                                      label: Text(s),
                                      selected: has,
                                      showCheckmark: true,
                                      checkmarkColor: _symptomColor,
                                      selectedColor: _symptomColor.withValues(
                                        alpha: isDark ? 0.22 : 0.1,
                                      ),
                                      backgroundColor: softFill,
                                      labelStyle: TextStyle(
                                        color: has ? _symptomColor : body,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      side: BorderSide(
                                        color: has ? _symptomColor : border,
                                      ),
                                      onSelected: (val) {
                                        update(() {
                                          if (val) {
                                            _selectedSymptoms.add(s);
                                          } else {
                                            _selectedSymptoms.remove(s);
                                          }
                                        });
                                        setState(() {});
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _selectedSymptoms.isEmpty
                              ? null
                              : () {
                                  update(_selectedSymptoms.clear);
                                  setState(() {});
                                },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: heading,
                            side: BorderSide(color: border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Clear',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          key: const Key('goshala_ai_symptoms_apply_btn'),
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            backgroundColor: Brand.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _selectedSymptoms.isEmpty
                                ? 'Done'
                                : 'Apply (${_selectedSymptoms.length})',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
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
    );
  }

  void _openAnimalPicker(bool isDark) {
    final animals = _animalsController.animals;
    if (animals.isEmpty) return;
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
    final accent = isDark ? const Color(0xFF86EFAC) : Brand.green;
    final current = _currentAnimal;

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.7,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Select animal',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: heading,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: animals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final a = animals[i];
                      final selected = a.id == current.id;
                      return Material(
                        color: selected
                            ? accent.withValues(alpha: isDark ? 0.14 : 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: selected ? accent : border),
                          ),
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: accent.withValues(
                              alpha: isDark ? 0.18 : 0.12,
                            ),
                            child: Text(
                              a.name.isNotEmpty
                                  ? a.name.substring(0, 1).toUpperCase()
                                  : '?',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                          ),
                          title: Text(
                            a.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: heading,
                            ),
                          ),
                          subtitle: Text(
                            _animalDetails(a),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          trailing: selected
                              ? Icon(Icons.check_circle_rounded, color: accent)
                              : null,
                          onTap: () {
                            setState(() => _selectedAnimalId = a.id);
                            Navigator.pop(ctx);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showHowItWorks(bool isDark) {
    final surface = isDark ? Brand.darkCard : Colors.white;
    final heading = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
    final accent = isDark ? const Color(0xFF86EFAC) : Brand.green;

    const steps = [
      (
        Icons.add_a_photo_rounded,
        'Capture',
        'Add a photo, short video, voice note or clinical symptom list.',
      ),
      (
        Icons.memory_rounded,
        'Analyze',
        'AI analysis is unavailable until the authenticated backend service is configured.',
      ),
      (
        Icons.assignment_turned_in_rounded,
        'Consult',
        'Contact a qualified veterinarian for clinical decisions.',
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'How AI Health Check works',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: heading,
                ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.16 : 0.1),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(steps[i].$1, color: accent, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. ${steps[i].$2}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: heading,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              steps[i].$3,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: muted,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _runAiAnalysis() {
    if (_inputCount == 0) {
      _showCompactMessage(
        'Add a photo, video, caretaker observation, or symptoms first.',
        bg: const Color(0xFFD97706),
      );
      return;
    }

    _showCompactMessage(
      'AI analysis is unavailable. Inputs have not been uploaded or submitted.',
      bg: const Color(0xFFD97706),
    );
  }

  String _animalDetails(Animal a) {
    final parts = <String>[
      a.species,
      if (a.breed.isNotEmpty) a.breed,
      if (a.age.isNotEmpty) a.age,
      if (a.tagNumber != null && a.tagNumber!.isNotEmpty) '#${a.tagNumber}',
    ];
    return parts.join(' • ');
  }

  Widget _aiTag(String text, Color color, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: isDark ? 0.22 : 0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final surface = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
    final heading = isDark ? Colors.white : Brand.forest;
    final bodyColor = isDark ? const Color(0xFFCBD5E1) : Brand.ink;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final accent = isDark ? const Color(0xFF86EFAC) : Brand.green;
    final softFill = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F3);

    final animal = _currentAnimal;
    final count = _inputCount;
    final healthy = animal.isHealthy;
    final statusColor = healthy
        ? const Color(0xFF16A34A)
        : const Color(0xFFD97706);

    final inputTiles = <Widget>[
      _buildDiagnosticTile(
        key: const Key('goshala_ai_image_input'),
        icon: Icons.camera_alt_rounded,
        color: _photoColor,
        title: 'Take Photo',
        subtitle: _imagePath == null
            ? 'Skin, wounds, swelling'
            : 'Selected locally • Not uploaded',
        hint: 'Optional',
        isReady: _imagePath != null,
        isDark: isDark,
        surface: surface,
        border: border,
        heading: heading,
        muted: muted,
        onTap: () => _openPhotoOptions(isDark),
      ),
      _buildDiagnosticTile(
        key: const Key('goshala_ai_video_input'),
        icon: Icons.videocam_rounded,
        color: _videoColor,
        title: 'Record Video',
        subtitle: _videoName == null
            ? 'Gait, posture, activity'
            : 'Selected locally • Not uploaded',
        hint: 'Optional',
        isReady: _videoName != null,
        isDark: isDark,
        surface: surface,
        border: border,
        heading: heading,
        muted: muted,
        onTap: () => _openVideoOptions(isDark),
      ),
      _buildDiagnosticTile(
        key: const Key('goshala_ai_voice_btn'),
        icon: Icons.mic_rounded,
        color: _voiceColor,
        title: 'Caretaker Note',
        subtitle: _caretakerObservation == null
            ? 'Enter an observation manually'
            : 'Observation saved locally',
        hint: 'Optional',
        isReady: _caretakerObservation != null,
        isDark: isDark,
        surface: surface,
        border: border,
        heading: heading,
        muted: muted,
        onTap: () => _openVoiceSheet(isDark),
      ),
      _buildDiagnosticTile(
        key: const Key('goshala_ai_symptoms_input'),
        icon: Icons.checklist_rounded,
        color: _symptomColor,
        title: 'Select Symptoms',
        subtitle: _selectedSymptoms.isEmpty
            ? 'Choose from clinical list'
            : '${_selectedSymptoms.length} symptom${_selectedSymptoms.length == 1 ? '' : 's'} selected',
        hint: 'Recommended',
        isReady: _selectedSymptoms.isNotEmpty,
        isDark: isDark,
        surface: surface,
        border: border,
        heading: heading,
        muted: muted,
        onTap: () => _openSymptomPicker(isDark),
      ),
    ];

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back_rounded, color: heading),
          ),
          title: Text(
            'AI Health Check',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: heading,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.info_outline_rounded, color: heading),
              tooltip: 'How it works',
              onPressed: () => _showHowItWorks(isDark),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: ListView(
          controller: _scrollCtrl,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            // 1. Clinical AI Triage Hero Banner (exact match to reference Image 2)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF0B3B2A), Color(0xFF14532D)]
                      : const [Brand.forest, Brand.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Brand.forest.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'AI SERVICE UNAVAILABLE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Clinical AI analysis is not configured',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Check your animal's health using photo, video, voice or symptoms.",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.biotech_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 2. Patient Card
            Text(
              'Patient',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: heading,
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: () => _openAnimalPicker(isDark),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: accent.withValues(
                          alpha: isDark ? 0.18 : 0.12,
                        ),
                        child: Text(
                          animal.name.isNotEmpty
                              ? animal.name.substring(0, 1).toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    animal.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: heading,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _aiTag(animal.status, statusColor, isDark),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _animalDetails(animal),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: softFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: border),
                        ),
                        child: Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // 3. Diagnostic Inputs Progress Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Inputs captured locally',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: heading,
                    ),
                  ),
                ),
                Text(
                  '$count of 4 added',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: count / 4,
                minHeight: 6,
                backgroundColor: border,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.insights_rounded, size: 14, color: muted),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _inputStatusLabel,
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 4. 2x2 Diagnostic Inputs Grid (exact match to reference Image 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: inputTiles[0]),
                  const SizedBox(width: 12),
                  Expanded(child: inputTiles[1]),
                ],
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: inputTiles[2]),
                  const SizedBox(width: 12),
                  Expanded(child: inputTiles[3]),
                ],
              ),
            ),

            // Optional attached Photo preview strip
            if (_imagePath != null && File(_imagePath!).existsSync()) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_imagePath!),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Diagnostic photo attached',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: heading,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, size: 18, color: muted),
                      onPressed: () => setState(() => _imagePath = null),
                    ),
                  ],
                ),
              ),
            ],

            if (_caretakerObservation != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _voiceColor.withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.format_quote_rounded,
                      color: _voiceColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Caretaker observation (local only)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: heading,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _caretakerObservation!,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: bodyColor,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _caretakerObservation = null),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Selected Symptoms Summary Card
            if (_selectedSymptoms.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Reported symptoms',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: heading,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _openSymptomPicker(isDark),
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'Edit',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedSymptoms.map((s) {
                        return InputChip(
                          label: Text(s),
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: bodyColor,
                          ),
                          backgroundColor: softFill,
                          side: BorderSide(color: border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          deleteIconColor: muted,
                          visualDensity: VisualDensity.compact,
                          onDeleted: () =>
                              setState(() => _selectedSymptoms.remove(s)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Disclaimer Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: softFill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined, size: 16, color: muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI analysis is unavailable. Inputs remain local and have not been uploaded or submitted. For clinical decisions, contact a qualified veterinarian. For emergencies call 1962.',
                      style: TextStyle(
                        fontSize: 11,
                        color: muted,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Container(
              key: const Key('goshala_ai_unavailable_card'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI analysis unavailable',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: heading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No diagnosis, risk score, or treatment recommendation has been generated. No animal health record was changed.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: bodyColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: BoxDecoration(
              color: bg,
              border: Border(
                top: BorderSide(color: border.withValues(alpha: 0.6)),
              ),
            ),
            child: SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                key: const Key('goshala_ai_run_analysis_btn'),
                onPressed: _runAiAnalysis,
                style: ElevatedButton.styleFrom(
                  backgroundColor: count == 0
                      ? Brand.green.withValues(alpha: 0.55)
                      : Brand.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: const Text('AI analysis unavailable'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiagnosticTile({
    required Key key,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String hint,
    required bool isReady,
    required bool isDark,
    required Color surface,
    required Color border,
    required Color heading,
    required Color muted,
    required VoidCallback onTap,
  }) {
    return Material(
      key: key,
      color: isReady ? color.withValues(alpha: isDark ? 0.14 : 0.06) : surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isReady ? color : border,
              width: isReady ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isReady
                          ? color
                          : color.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: isReady ? Colors.white : color,
                      size: 21,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isReady
                        ? Icons.check_circle_rounded
                        : Icons.add_circle_outline_rounded,
                    color: isReady ? color : muted.withValues(alpha: 0.7),
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: heading,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: muted, height: 1.3),
              ),
              const SizedBox(height: 12),
              _aiTag(isReady ? 'Added' : hint, isReady ? color : muted, isDark),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 3. DOCTOR PRESCRIPTIONS HISTORY SCREEN (Current + Complete Past History)
// =============================================================================

class GoshalaAnimalPrescriptionsScreen extends StatefulWidget {
  const GoshalaAnimalPrescriptionsScreen({
    required this.animal,
    required this.prescriptions,
    super.key,
  });

  final Animal animal;
  final List<GoshalaDoctorRxRecord> prescriptions;

  @override
  State<GoshalaAnimalPrescriptionsScreen> createState() =>
      _GoshalaAnimalPrescriptionsScreenState();
}

class _GoshalaAnimalPrescriptionsScreenState
    extends State<GoshalaAnimalPrescriptionsScreen> {
  String _filter = 'All';
  final Set<String> _savingIds = {};
  final Set<String> _savedIds = {};

  List<GoshalaDoctorRxRecord> get _visible {
    if (_filter == 'Current') {
      return widget.prescriptions.where((r) => r.isCurrent).toList();
    }
    if (_filter == 'Past History') {
      return widget.prescriptions.where((r) => !r.isCurrent).toList();
    }
    return widget.prescriptions;
  }

  Future<void> _savePdf(VetPrescription rx) async {
    if (_savingIds.contains(rx.id)) return;
    setState(() => _savingIds.add(rx.id));
    try {
      final saved = await PrescriptionStorageService.instance
          .savePrescriptionToDevice(rx);
      if (!mounted) return;
      setState(() {
        _savingIds.remove(rx.id);
        _savedIds.add(rx.id);
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${saved.fileName} to ${saved.folderLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: Brand.forest,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _savingIds.remove(rx.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final list = _visible;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prescriptions',
              style: TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            Text(
              '${widget.animal.name} • Current & Complete History',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Current', 'Past History'].map((f) {
                  final selected = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        f,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selected ? Colors.white : titleColor,
                        ),
                      ),
                      selected: selected,
                      selectedColor: isDark
                          ? const Color(0xFF15803D)
                          : Brand.forest,
                      backgroundColor: cardBg,
                      side: BorderSide(color: selected ? Brand.forest : border),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final rec = list[idx];
                final rx = rec.prescription;
                final isSaved = _savedIds.contains(rx.id);
                final isSaving = _savingIds.contains(rx.id);

                return Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: rec.isCurrent
                          ? Brand.green.withValues(alpha: 0.4)
                          : border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: rec.isCurrent
                                  ? Brand.green.withValues(alpha: 0.14)
                                  : muted.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              rec.isCurrent ? 'Current Rx' : 'Past History',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: rec.isCurrent
                                    ? (isDark
                                          ? const Color(0xFF86EFAC)
                                          : Brand.green)
                                    : muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              rec.dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              rx.id,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rx.condition,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Prescribed by ${rx.doctorName} • ${rx.doctorQualification}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Divider(height: 1, color: border),
                      const SizedBox(height: 10),
                      ...rx.medications.map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.medication_rounded,
                                  size: 16,
                                  color: Brand.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${m.name} (${m.duration})',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: titleColor,
                                      ),
                                    ),
                                    Text(
                                      m.instructions.isNotEmpty
                                          ? '${m.dosage} • ${m.instructions}'
                                          : m.dosage,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (rx.withdrawalAdvisory.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Brand.darkSurface
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFD97706)
                                  .withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            rx.withdrawalAdvisory,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: isSaving ? null : () => _savePdf(rx),
                          icon: Icon(
                            isSaved
                                ? Icons.check_circle_rounded
                                : Icons.download_rounded,
                            size: 17,
                          ),
                          label: Text(
                            isSaved
                                ? 'Saved to Device Storage'
                                : (isSaving
                                      ? 'Saving PDF...'
                                      : 'Save Prescription PDF'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.forest,
                            side: BorderSide(color: border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 4. DOCTOR-ONLY TREATMENT PLAN SCREEN (Strictly Doctor Prescribed)
// =============================================================================

class GoshalaAnimalTreatmentPlanScreen extends StatelessWidget {
  const GoshalaAnimalTreatmentPlanScreen({
    required this.animal,
    required this.plans,
    super.key,
  });

  final Animal animal;
  final List<GoshalaDoctorRxRecord> plans;

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Treatment Plan',
              style: TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            Text(
              '${animal.name} • Doctor Prescribed Only',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Lock Banner emphasizing Doctor-Only authorship
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : const Color(0xFFEAFBF0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Brand.green.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: Brand.green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Doctor Prescribed Plan Only • Treatment plans are issued and updated exclusively by registered veterinary doctors.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          ...plans.map((plan) {
            final rx = plan.prescription;
            final progress = (plan.completedDays / plan.totalDays).clamp(
              0.0,
              1.0,
            );
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: plan.isCurrent
                      ? Brand.green.withValues(alpha: 0.42)
                      : border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: plan.isCurrent
                                ? Brand.green.withValues(alpha: 0.14)
                                : muted.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            plan.planStatusLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: plan.isCurrent
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Brand.green)
                                  : muted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Follow-up: ${plan.followUpDate}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rx.condition,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Doctor: ${rx.doctorName} (${rx.doctorQualification})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: isDark
                          ? Brand.darkBorder
                          : Brand.green.withValues(alpha: 0.14),
                      color: const Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Doctor Treatment Phases',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...rx.treatmentSteps.map(
                    (step) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkSurface : Brand.cream,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Brand.green.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  step.phase,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFF86EFAC)
                                        : Brand.forest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  step.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            step.details,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: isDark
                                  ? const Color(0xFFCBD5E1)
                                  : Brand.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (rx.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Doctor Care Instructions',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...rx.notes.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: Brand.green,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                n,
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
