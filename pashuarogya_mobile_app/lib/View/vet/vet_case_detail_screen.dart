import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_case_detail_model.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Model/vet/vet_knowledge_item.dart';
import '../../Model/vet/vet_prescription_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_veterinary_repository.dart';
import '../../Services/backend_health_repository.dart';
import '../../Services/vet_navigation_service.dart';
import '../animals/animal_profile_screen.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';
import 'vet_ai_health_analysis_screen.dart';
import 'vet_chat_screen.dart';
import 'vet_more_screen.dart';
import 'vet_prescription_screen.dart';
import 'vet_resource_detail_screen.dart';

/// Dedicated clinical Case Details screen for veterinarians with 4 structured
/// tabs (Overview, AI Report, History, Owner), primary consultation/call/chat
/// redirect actions, and a doctor-focused More clinical actions sheet.
class VetCaseDetailScreen extends StatefulWidget {
  const VetCaseDetailScreen({
    required this.caseData,
    this.doctorName = 'Veterinarian',
    this.onNavigateTab,
    super.key,
  });

  final VetCaseDetailData caseData;
  final String doctorName;
  final ValueChanged<int>? onNavigateTab;

  @override
  State<VetCaseDetailScreen> createState() => _VetCaseDetailScreenState();
}

class _VetCaseDetailScreenState extends State<VetCaseDetailScreen> {
  static const List<String> _tabs = [
    'Overview',
    'AI Report',
    'History',
    'Owner',
  ];

  int _selectedTabIndex = 0;
  late VetCaseDetailData _caseData;
  final _veterinaryRepository = BackendVeterinaryRepository();
  final _healthRepository = BackendHealthRepository();
  bool _isRespondingToAssignment = false;

  @override
  void initState() {
    super.initState();
    _caseData = widget.caseData;
  }

  Future<void> _respondToAssignment(bool accept) async {
    final assignmentId = _caseData.assignmentId;
    if (assignmentId == null || assignmentId.isEmpty) return;
    if (_isRespondingToAssignment) return;
    setState(() => _isRespondingToAssignment = true);
    try {
      await _veterinaryRepository.respondToAssignment(
        assignmentId: assignmentId,
        accept: accept,
        reason: accept ? null : 'Assignment declined from the mobile app.',
      );
      if (!mounted) return;
      setState(() {
        _caseData = _caseData.copyWith(
          assignmentStatus: accept ? 'ACCEPTED' : 'REJECTED',
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept ? 'Assignment accepted.' : 'Assignment declined.',
          ),
          backgroundColor: Brand.forest,
        ),
      );
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _isRespondingToAssignment = false);
      }
    }
  }

  VetKnowledgeItem? _findMatchingKnowledgeItem() {
    final items = VetKnowledgeRepository.getItems();
    if (_caseData.knowledgeItemId != null) {
      for (final item in items) {
        if (item.id == _caseData.knowledgeItemId) return item;
      }
    }
    final condLower = _caseData.possibleCondition.toLowerCase();
    for (final item in items) {
      if (condLower.contains(item.title.toLowerCase().split(' ').first)) {
        return item;
      }
    }
    return items.isNotEmpty ? items.first : null;
  }

  Animal _resolveLinkedAnimal() {
    final existing = AnimalsController().animals;
    for (final a in existing) {
      if (a.name.toLowerCase() == _caseData.animalName.toLowerCase() ||
          (a.tagNumber != null &&
              a.tagNumber!.toLowerCase() == _caseData.tag.toLowerCase())) {
        return a;
      }
    }
    return _caseData.toAnimalModel();
  }

  void _openConsultation({int initialTab = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConsultationScreen(
          doctorName: widget.doctorName,
          animalName: _caseData.animalDisplayTitle,
          animalId: _caseData.tag,
          initialTab: initialTab,
          farmerLocation: _caseData.location,
        ),
      ),
    );
  }

  VetDoctor _buildAuthenticatedDoctor() {
    final s = AppState.instance;
    final name = s.displayName?.trim().isNotEmpty == true
        ? s.displayName!.trim()
        : widget.doctorName;
    final id = s.email?.trim().isNotEmpty == true ? s.email!.trim() : 'self';
    final area = [s.village, s.district]
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty)
        .join(', ');
    return VetDoctor(
      id: id,
      name: name,
      marathiName: name,
      qualification: 'Registered Veterinarian',
      specialization: 'Veterinary Care',
      experienceYears: 0,
      registrationNumber: '',
      rating: 0,
      reviewCount: 0,
      distanceKm: 0,
      fee: 0,
      isAvailable: true,
      phone: s.phone ?? '',
      email: s.email ?? '',
      tags: const [],
      about: '',
      clinic: VetClinicInfo(
        name: area.isNotEmpty ? area : 'Veterinary Practice',
        marathiName: area.isNotEmpty ? area : 'Veterinary Practice',
        hospitalType: 'Veterinary',
        address: area,
        landmark: '',
        timings: '',
        emergencyAvailable: false,
        emergencyContact: s.phone ?? '',
        landlineContact: s.phone ?? '',
        facilities: const [],
        latitude: 0,
        longitude: 0,
        distanceKm: 0,
        travelEstimate: '',
      ),
      reviews: const [],
      ratingDistribution: const {},
    );
  }

  void _openFarmerChat() {
    final doc = _buildAuthenticatedDoctor();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VetChatScreen(
          doctor: doc,
          farmerLocation: _caseData.location,
          isDoctorView: true,
        ),
      ),
    );
  }

  void _openWritePrescription() {
    final doc = _buildAuthenticatedDoctor();
    final rx = VetPrescription.fromCase(
      _caseData,
      doctorName: doc.name,
      doctorId: doc.id,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VetPrescriptionScreen(
          prescription: rx,
          doctor: doc,
          farmerLocation: _caseData.location,
        ),
      ),
    );
  }

  void _openFarmDirections() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FarmerLocationMapScreen(location: _caseData.location),
      ),
    );
  }

  void _openAnimalMedicalRecords() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnimalProfileScreen(
          animal: _resolveLinkedAnimal(),
          isDoctorView: true,
        ),
      ),
    );
  }

  void _openKnowledgeProtocol() {
    final item = _findMatchingKnowledgeItem();
    if (item != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VetResourceDetailScreen(item: item)),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VetResourcesDetailView(isDark: Brand.isDark(context)),
        ),
      );
    }
  }

  Future<void> _openAiHealthAnalysis() async {
    final updated = await Navigator.push<VetCaseDetailData>(
      context,
      MaterialPageRoute(
        builder: (_) => VetAiHealthAnalysisScreen(caseData: _caseData),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _caseData = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'AI Health Report updated with latest multimodal scan.',
          ),
          backgroundColor: Brand.forest,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _shareCaseSummary() async {
    final summary =
        'PashuArogya Clinical Case ${_caseData.id}\n'
        'Patient: ${_caseData.animalName} (${_caseData.animalSubtitle} • Tag: ${_caseData.tag})\n'
        'Risk: ${_caseData.triage} • AI Confidence: ${_caseData.aiConfidence}%\n'
        'Possible Condition: ${_caseData.possibleCondition}\n'
        'Farmer: ${_caseData.location.farmerName} (${_caseData.location.village})\n'
        'GPS: ${_caseData.location.formattedCoordinates}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Clinical case summary copied for sharing / handoff.'),
        backgroundColor: Brand.forest,
      ),
    );
  }

  void _showAnimalPassportQrSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.qr_code_2_rounded,
                  size: 72,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${_caseData.animalName} • INAPH Digital Passport',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ear Tag: ${_caseData.tag} • ${_caseData.breed}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Owner: ${_caseData.location.farmerName} • ${_caseData.location.village}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openAnimalMedicalRecords();
                  },
                  icon: const Icon(Icons.medical_information_rounded, size: 18),
                  label: const Text('Open Full Medical Records'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
    );
  }

  void _showDoctorMoreActionsSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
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
              const SizedBox(height: 14),
              Text(
                AppLanguage.t('Doctor Clinical Actions'),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Case ${_caseData.id} • ${_caseData.animalName} (${_caseData.tag})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 14),
              _moreActionTile(
                icon: Icons.receipt_long_rounded,
                iconColor: Brand.green,
                title: AppLanguage.t('Write E-Prescription (Rx)'),
                subtitle: AppLanguage.t(
                  'Prescribe medication, dosage & withdrawal period',
                ),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _openWritePrescription();
                },
              ),
              _moreActionTile(
                icon: Icons.auto_awesome_rounded,
                iconColor: const Color(0xFF16A34A),
                title: AppLanguage.t('AI Health Analysis'),
                subtitle: AppLanguage.t(
                  'Re-analyze images, video, vitals & symptoms',
                ),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _openAiHealthAnalysis();
                },
              ),
              _moreActionTile(
                icon: Icons.directions_rounded,
                iconColor: const Color(0xFF2563EB),
                title: AppLanguage.t('Farm Location & Directions'),
                subtitle:
                    '${_caseData.location.village} • ${AppLanguage.t('Directions')}',
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _openFarmDirections();
                },
              ),
              _moreActionTile(
                icon: Icons.medical_information_rounded,
                iconColor: const Color(0xFF0D9488),
                title: AppLanguage.t('Animal Medical Records'),
                subtitle: AppLanguage.t('Open Full Animal Medical Records'),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _openAnimalMedicalRecords();
                },
              ),
              _moreActionTile(
                icon: Icons.calendar_month_rounded,
                iconColor: const Color(0xFFD97706),
                title: AppLanguage.t('Schedule Follow-Up Visit'),
                subtitle: AppLanguage.t(
                  'Appointments, calendar availability and emergency shifts',
                ),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _showScheduleFollowUpDialog(isDark);
                },
              ),
              _moreActionTile(
                icon: Icons.menu_book_rounded,
                iconColor: const Color(0xFF7C3AED),
                title: AppLanguage.t('Clinical Protocol & Dosage Guide'),
                subtitle:
                    '${_caseData.possibleCondition} • ${AppLanguage.t('Treatment')}',
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _openKnowledgeProtocol();
                },
              ),
              _moreActionTile(
                icon: Icons.emergency_share_rounded,
                iconColor: Colors.redAccent,
                title: AppLanguage.t('Update Case Status / Escalate 1962'),
                subtitle: AppLanguage.t(_caseData.caseStatus),
                isDark: isDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _showUpdateCaseStatusSheet(isDark);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: isDark ? 0.2 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 13,
            color: isDark ? Brand.darkMuted : Brand.muted,
          ),
        ),
      ),
    );
  }

  void _showScheduleFollowUpDialog(bool isDark) {
    String selectedWindow = 'Tomorrow • 10:30 AM';
    String selectedMode = 'Farm Visit';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          backgroundColor: isDark ? Brand.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Schedule Follow-Up Visit',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Patient: ${_caseData.animalName} (${_caseData.location.farmerName})',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Follow-Up Timing',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children:
                    const [
                      'Tomorrow • 10:30 AM',
                      'In 2 Days • 04:00 PM',
                      'In 5 Days • 11:00 AM',
                    ].map((slot) {
                      final sel = selectedWindow == slot;
                      return ChoiceChip(
                        label: Text(slot, style: const TextStyle(fontSize: 11)),
                        selected: sel,
                        onSelected: (_) =>
                            setDState(() => selectedWindow = slot),
                        selectedColor: isDark ? Brand.darkPale : Brand.forest,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: sel
                              ? (isDark
                                    ? const Color(0xFF86EFAC)
                                    : Colors.white)
                              : (isDark ? Brand.darkText : Brand.ink),
                        ),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Visit Mode',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children:
                    const [
                      'Farm Visit',
                      'HD Video Consult',
                      'In-Clinic Checkup',
                    ].map((m) {
                      final sel = selectedMode == m;
                      return ChoiceChip(
                        label: Text(m, style: const TextStyle(fontSize: 11)),
                        selected: sel,
                        onSelected: (_) => setDState(() => selectedMode = m),
                        selectedColor: isDark ? Brand.darkPale : Brand.green,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: sel
                              ? (isDark
                                    ? const Color(0xFF86EFAC)
                                    : Colors.white)
                              : (isDark ? Brand.darkText : Brand.ink),
                        ),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _caseData = _caseData.copyWith(
                    caseStatus: 'Follow-Up Scheduled',
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$selectedMode scheduled for ${_caseData.animalName} ($selectedWindow).',
                    ),
                    backgroundColor: Brand.forest,
                    action: widget.onNavigateTab != null
                        ? SnackBarAction(
                            label: 'Open Schedule',
                            textColor: const Color(0xFF86EFAC),
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onNavigateTab?.call(3);
                            },
                          )
                        : null,
                    duration: const Duration(seconds: 5),
                    persist: false,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Follow-Up'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateCaseStatusSheet(bool isDark) {
    final statuses = [
      (
        label: 'Resolved / Discharged',
        desc: 'Animal recovered; close active clinical handoff',
        icon: Icons.check_circle_rounded,
        color: Brand.green,
      ),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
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
              const SizedBox(height: 14),
              Text(
                'Update Case Status',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 10),
              ...statuses.map((s) {
                final isCurrent = _caseData.caseStatus == s.label;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isDark ? Brand.darkCard : Brand.cream,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Icon(s.icon, color: s.color),
                      title: Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      subtitle: Text(
                        s.desc,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      trailing: isCurrent
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: Brand.green,
                            )
                          : null,
                      onTap: () async {
                        try {
                          final response = await _healthRepository
                              .transitionCase(
                                caseId: _caseData.id,
                                command: 'RESOLVE',
                                reason: 'Resolved by assigned veterinarian.',
                              );
                          if (!mounted || !ctx.mounted) return;
                          setState(() {
                            _caseData = _caseData.copyWith(
                              caseStatus:
                                  response['status']?.toString() ?? 'RESOLVED',
                            );
                          });
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Case ${_caseData.id} resolved by the server.',
                              ),
                              backgroundColor: Brand.forest,
                            ),
                          );
                        } on BackendApiException catch (error) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.message)),
                            );
                          }
                        }
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF7F9F7),
        elevation: 0,
        leading: BackButton(color: isDark ? Colors.white : Brand.ink),
        title: Text(
          AppLanguage.t('Case Details'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 19,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Share Case Summary',
            icon: Icon(
              Icons.share_outlined,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              size: 22,
            ),
            onPressed: _shareCaseSummary,
          ),
          IconButton(
            tooltip: 'Animal Health Passport & Tag',
            icon: Icon(
              Icons.qr_code_scanner_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              size: 22,
            ),
            onPressed: () => _showAnimalPassportQrSheet(isDark),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Animal Photo & Risk Hero Header
                  _buildAnimalHeroHeader(isDark),
                  const SizedBox(height: 16),

                  if (_caseData.assignmentId != null &&
                      _caseData.assignmentStatus == 'PENDING') ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Brand.darkBorder : Brand.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'New assignment',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Accept only if you can take responsibility for this case.',
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _isRespondingToAssignment
                                      ? null
                                      : () => _respondToAssignment(false),
                                  child: const Text('Decline'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isRespondingToAssignment
                                      ? null
                                      : () => _respondToAssignment(true),
                                  child: const Text('Accept'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 2. 4-Tab Segmented Bar (Overview | AI Report | History | Owner)
                  _buildSegmentedTabBar(isDark),
                  const SizedBox(height: 18),

                  // 3. Selected Tab Content
                  if (_selectedTabIndex == 0) _buildOverviewTab(isDark),
                  if (_selectedTabIndex == 1) _buildAiReportTab(isDark),
                  if (_selectedTabIndex == 2) _buildHistoryTab(isDark),
                  if (_selectedTabIndex == 3) _buildOwnerTab(isDark),
                ],
              ),
            ),
          ),

          // 4. Sticky Bottom Consultation & Quick Action Dock
          _buildBottomActionDock(isDark),
        ],
      ),
    );
  }

  Widget _buildAnimalHeroHeader(bool isDark) {
    final isEmergency = _caseData.riskColor == Colors.redAccent;
    final badgeBg = isEmergency
        ? const Color(0xFFEF4444)
        : (_caseData.riskColor == Brand.amber
              ? const Color(0xFFFDB041)
              : _caseData.riskColor);
    final badgeTextColor = _caseData.riskColor == Brand.amber
        ? const Color(0xFF3F2305)
        : Colors.white;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Animal Rounded Photo
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Brand.darkBorder : Colors.white,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            _caseData.imageAsset,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: isDark ? Brand.darkPale : Brand.pale,
              child: Icon(
                Icons.pets_rounded,
                size: 40,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Name, Species/Age/Gender & Risk Badge Pill
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _caseData.animalName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                    ),
                  ),
                  if (_caseData.caseStatus != 'Active Review')
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Brand.darkPale
                              : Brand.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _caseData.caseStatus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                _caseData.animalSubtitle,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Brand.darkMuted : const Color(0xFF526058),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_caseData.breed} • Tag: ${_caseData.tag}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
              const SizedBox(height: 9),

              // Prominent Risk Level Pill Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: badgeBg.withValues(alpha: 0.28),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isEmergency
                            ? Icons.priority_high_rounded
                            : Icons.warning_amber_rounded,
                        size: 13,
                        color: badgeBg,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        AppLanguage.t(_caseData.triage),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedTabBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : const Color(0xFFEDF2EE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final selected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              key: Key('case_detail_tab_$index'),
              onTap: () => setState(() => _selectedTabIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? (isDark ? Brand.darkCard : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.25 : 0.06,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLanguage.t(_tabs[index]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w900
                            : FontWeight.w700,
                        color: selected
                            ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                            : (isDark
                                  ? Brand.darkMuted
                                  : const Color(0xFF64748B)),
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 2.5,
                      width: selected ? 34 : 0,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // TAB 1: OVERVIEW (Matches Reference Screenshot)
  Widget _buildOverviewTab(bool isDark) {
    final confidenceRatio = (_caseData.aiConfidence / 100.0).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Key Observations
        Text(
          AppLanguage.t('Key Observations'),
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        const SizedBox(height: 10),
        ..._caseData.keyObservations.map(
          (obs) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    obs,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Brand.darkText : const Color(0xFF334155),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // AI Analysis Section
        Text(
          'AI Analysis',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              'Confidence ${_caseData.aiConfidence}%',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Brand.darkText : const Color(0xFF334155),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final barWidth = constraints.maxWidth;
                  final fillWidth = (barWidth * confidenceRatio).clamp(
                    12.0,
                    barWidth,
                  );
                  return SizedBox(
                    height: 14,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 8,
                          width: barWidth,
                          decoration: BoxDecoration(
                            color: isDark
                                ? Brand.darkBorder
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        Container(
                          height: 8,
                          width: fillWidth,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0D7A46), Color(0xFF22C55E)],
                            ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        Positioned(
                          left: (fillWidth - 7).clamp(0.0, barWidth - 14),
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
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
        const SizedBox(height: 14),

        // Possible Condition Card (tappable -> Knowledge Base Protocol)
        Material(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _openKnowledgeProtocol,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.health_and_safety_rounded,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Possible Condition',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _caseData.possibleCondition,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Farmer's Description Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF451A03)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_pin_rounded,
                  color: Color(0xFFF59E0B),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Farmer\'s Description',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _caseData.farmerDescription,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: isDark
                            ? Brand.darkText
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // TAB 2: AI REPORT
  Widget _buildAiReportTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Doctor AI Re-Analysis Action Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF166534)
                  : Brand.green.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.document_scanner_rounded,
                  size: 21,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLanguage.t('Run Fresh AI Health Scan'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppLanguage.t('Re-analyze photo, video & symptoms'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Brand.darkMuted : Brand.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                key: const Key('case_detail_ai_analyze_btn'),
                onPressed: _openAiHealthAnalysis,
                icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                label: Text(
                  AppLanguage.t('AI Analyze'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF15803D)
                      : Brand.forest,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Differential Diagnosis Breakdown
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    size: 19,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLanguage.t('AI Differential Diagnosis'),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _caseData.aiObservation,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: isDark ? Brand.darkText : Brand.ink,
                ),
              ),
              const SizedBox(height: 12),
              ..._caseData.differentials.map(
                (diff) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              diff.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : Brand.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${diff.confidence}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: diff.confidence / 100.0,
                          minHeight: 7,
                          backgroundColor: isDark
                              ? Brand.darkBg
                              : const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            diff.confidence >= 60 ? Brand.green : Brand.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Vitals Grid
        Text(
          'Reported Vitals & Activity Metrics',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.35,
          children: _caseData.vitals.entries.map((entry) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Brand.darkMuted : Brand.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // Recommended Clinical Protocol Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkPale : Brand.pale,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF166534)
                  : Brand.green.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.medication_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Suggested Clinical Protocol & Dosage',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _caseData.recommendedProtocol,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openKnowledgeProtocol,
                      icon: const Icon(Icons.menu_book_rounded, size: 15),
                      label: const Text(
                        'Clinical Guide',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : Brand.forest,
                        side: BorderSide(
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openConsultation(initialTab: 1),
                      icon: const Icon(Icons.receipt_long_rounded, size: 15),
                      label: const Text(
                        'Write Rx',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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

  // TAB 3: HISTORY
  Widget _buildHistoryTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clinical & Vaccination History',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 10),
        ..._caseData.historyEntries.map(
          (entry) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Brand.green.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.outcome,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.date} • ${entry.doctor}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Medication / Action: ${entry.medication}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Brand.darkText : Brand.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _openAnimalMedicalRecords,
            icon: const Icon(Icons.medical_information_rounded, size: 17),
            label: const Text(
              'Open Full Animal Medical Records',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? const Color(0xFF15803D) : Brand.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // TAB 4: OWNER
  Widget _buildOwnerTab(bool isDark) {
    final loc = _caseData.location;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                    child: Icon(
                      Icons.person_rounded,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.farmerName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          loc.phone,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: _caseData.riskColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.village,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          loc.fullAddress,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: isDark ? Brand.darkText : Brand.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Landmark: ${loc.landmark}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'GPS: ${loc.formattedCoordinates}',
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
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openFarmDirections,
                  icon: const Icon(Icons.directions_rounded, size: 17),
                  label: const Text(
                    'View Farm Location & Directions',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final launched = await VetNavigationService.instance
                            .callFarmer(loc.phone);
                        if (!mounted) return;
                        if (!launched) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Calling ${loc.farmerName} (${loc.phone})...',
                              ),
                              backgroundColor: Brand.forest,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.phone_rounded, size: 16),
                      label: const Text(
                        'Call Farmer',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : Brand.forest,
                        side: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.green,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openFarmerChat,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                      ),
                      label: const Text('Chat', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : Brand.forest,
                        side: BorderSide(
                          color: isDark ? Brand.darkBorder : Brand.green,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkPale : Brand.pale,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                size: 18,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'DPDP Smart Handoff Consent Verified • Reported ${_caseData.reportedTime}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionDock(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Full-width Primary Emerald "Start Consultation" Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('case_detail_start_consultation'),
                onPressed: () => _openConsultation(initialTab: 0),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF15803D)
                      : Brand.forest,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  AppLanguage.t('Start Consultation'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Bottom 3 Pill Buttons: Video Call | Chat | More
            Row(
              children: [
                Expanded(
                  child: _secondaryDockButton(
                    key: const Key('case_detail_video_call'),
                    icon: Icons.videocam_rounded,
                    label: AppLanguage.t('Video Call'),
                    isDark: isDark,
                    onTap: () => _openConsultation(initialTab: 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _secondaryDockButton(
                    key: const Key('case_detail_chat'),
                    icon: Icons.chat_bubble_rounded,
                    label: AppLanguage.t('Chat'),
                    isDark: isDark,
                    onTap: _openFarmerChat,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _secondaryDockButton(
                    key: const Key('case_detail_more'),
                    icon: Icons.medical_services_rounded,
                    label: AppLanguage.t('More'),
                    isDark: isDark,
                    onTap: () => _showDoctorMoreActionsSheet(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _secondaryDockButton({
    required Key key,
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      key: key,
      color: isDark ? Brand.darkCard : const Color(0xFFF4F7F5),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Brand.darkBorder : const Color(0xFFE2EBE4),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
