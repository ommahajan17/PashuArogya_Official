import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_treatment_repository.dart';

class VaccinationScheduleScreen extends StatefulWidget {
  const VaccinationScheduleScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<VaccinationScheduleScreen> createState() => _VaccinationScheduleScreenState();
}

class _VaccineInfo {
  final String id;
  final String name;
  final String marathiName;
  final String diseaseDescription;
  final String frequency;
  final String recommendedTime;
  final String doseRoute;
  final String targetAnimals;
  final String defaultStatus;
  final String nextDueDate;

  const _VaccineInfo({
    required this.id,
    required this.name,
    required this.marathiName,
    required this.diseaseDescription,
    required this.frequency,
    required this.recommendedTime,
    required this.doseRoute,
    required this.targetAnimals,
    required this.defaultStatus,
    required this.nextDueDate,
  });
}

class _VaccinationScheduleScreenState extends State<VaccinationScheduleScreen> {
  late Animal _currentAnimal;
  final List<Map<String, Object?>> _serverVaccinations = [];

  static const List<_VaccineInfo> _nationalVaccines = [
    _VaccineInfo(
      id: 'fmd',
      name: 'FMD (Foot & Mouth Disease)',
      marathiName: 'लाळ-खुरकूत (एफ.एम.डी.)',
      diseaseDescription: 'Highly contagious viral blister disease causing severe milk drop & lameness.',
      frequency: 'Every 6 Months (Bi-annual)',
      recommendedTime: 'February / March & August / September',
      doseRoute: '2 ml Subcutaneous (S/C)',
      targetAnimals: 'All cattle and buffaloes aged 4+ months',
      defaultStatus: 'Due Soon',
      nextDueDate: 'Within 25 Days',
    ),
    _VaccineInfo(
      id: 'hs',
      name: 'HS (Hemorrhagic Septicemia)',
      marathiName: 'घटसर्प (एच.एस.)',
      diseaseDescription: 'Acute deadly throat swelling & respiratory distress before monsoons.',
      frequency: 'Annual (Once a year)',
      recommendedTime: 'May / June (Pre-monsoon mandatory)',
      doseRoute: '3 ml Subcutaneous (S/C)',
      targetAnimals: 'Cattle & Buffaloes aged 6+ months',
      defaultStatus: 'Completed',
      nextDueDate: 'Due next May',
    ),
    _VaccineInfo(
      id: 'bq',
      name: 'BQ (Black Quarter)',
      marathiName: 'फऱ्या रोग (बी.क्यू.)',
      diseaseDescription: 'Rapidly fatal bacterial infection causing hot painful swelling on thigh muscle.',
      frequency: 'Annual (Once a year)',
      recommendedTime: 'May / June (Pre-monsoon)',
      doseRoute: '2 ml Subcutaneous (S/C)',
      targetAnimals: 'Young cattle & buffaloes (6 months to 2 years)',
      defaultStatus: 'Due Soon',
      nextDueDate: 'Within 15 Days',
    ),
    _VaccineInfo(
      id: 'brucellosis',
      name: 'Brucellosis (Strain 19)',
      marathiName: 'ब्रुसेलोसिस (गर्भपात प्रतिबंधक)',
      diseaseDescription: 'Zoonotic infection causing late-term abortions and infertility.',
      frequency: 'Once in Lifetime',
      recommendedTime: 'Female calves aged 4 to 8 months only',
      doseRoute: '2 ml Subcutaneous (S/C)',
      targetAnimals: 'Female calves (4-8 months old)',
      defaultStatus: 'Completed',
      nextDueDate: 'Lifelong protection achieved',
    ),
    _VaccineInfo(
      id: 'theileriosis',
      name: 'Theileriosis / Anthrax',
      marathiName: 'गोचीड ताप / काळपुळी',
      diseaseDescription: 'Tick-transmitted blood protozoa causing high fever, anemia & swollen lymph nodes.',
      frequency: 'Annual in endemic zones',
      recommendedTime: 'Before high tick season (April - May)',
      doseRoute: '3 ml Subcutaneous (S/C)',
      targetAnimals: 'Crossbred cattle & exotic breeds',
      defaultStatus: 'Completed',
      nextDueDate: 'Next year March',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentAnimal = widget.animal;
    _loadServerVaccinations();
  }

  Future<void> _loadServerVaccinations() async {
    final backendId = _currentAnimal.backendId?.trim();
    if (backendId == null || backendId.isEmpty) return;
    try {
      final records = await BackendTreatmentRepository().getPreventiveRecords(
        backendId,
      );
      final raw = records['vaccinations'];
      if (!mounted || raw is! List) return;
      setState(() {
        _serverVaccinations
          ..clear()
          ..addAll(
            raw.whereType<Map>().map((e) => Map<String, Object?>.from(e)),
          );
      });
    } catch (_) {}
  }

  void _refreshAnimal() {
    final updated = AnimalsController().findById(_currentAnimal.id);
    if (updated != null && mounted) {
      setState(() {
        _currentAnimal = updated;
      });
    }
    _loadServerVaccinations();
  }

  bool _isVaccineGiven(String vaccineId) {
    final search = vaccineId.toLowerCase();
    for (final row in _serverVaccinations) {
      final name = (row['vaccine'] ?? row['vaccine_name'] ?? row['name'] ?? '').toString().toLowerCase();
      if (name.contains(search)) return true;
    }
    for (final act in _currentAnimal.activities) {
      if (act.type == ActivityType.vaccine && act.title.toLowerCase().contains(search)) {
        return true;
      }
    }
    if (_currentAnimal.lastVaccine.toLowerCase().contains(search)) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vaccination Schedule',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            Text(
              '${_currentAnimal.name} • ${_currentAnimal.tagNumber ?? _currentAnimal.id}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ],
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Brand.forest,
        ),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Record Vaccine',
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            onPressed: () => _openRecordVaccineSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          // Animal identity banner
          _buildAnimalIdentityCard(isDark),
          const SizedBox(height: 14),

          // National Programme Info Banner
          _buildNationalInfoCard(),
          const SizedBox(height: 18),

          // Schedule Section Header
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, size: 20, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'National Livestock Vaccines',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_nationalVaccines.length} Vaccines',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Vaccine Cards
          ..._nationalVaccines.map((v) => _buildVaccineCard(v, isDark)),

          const SizedBox(height: 20),

          // Vaccination History Log Section
          _buildHistorySection(isDark),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          border: Border(top: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF065F46) : Brand.forest,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              icon: const Icon(Icons.vaccines_rounded, size: 20),
              label: Text(
                AppLanguage.tr(en: 'Record Vaccination', mr: 'Record Vaccination (लस नोंदवा)'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              onPressed: () => _openRecordVaccineSheet(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimalIdentityCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Brand.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: isDark ? Brand.darkPale : Brand.pale,
            child: Icon(
              _currentAnimal.species.toLowerCase().contains('buff')
                  ? Icons.pets_rounded
                  : Icons.grass_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _currentAnimal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF052e16) : Brand.green.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _currentAnimal.breed,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF4ADE80) : Brand.green,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Tag: ${_currentAnimal.tagNumber ?? 'Unassigned'} • Age: ${_currentAnimal.age}',
                  style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last Vaccine: ${_currentAnimal.lastVaccine}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNationalInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Brand.forest, Brand.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_rounded, color: Colors.white, size: 30),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'National Livestock Mission (NADCP)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Free FMD and Brucellosis vaccination provided at government veterinary dispensaries.',
                  style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineCard(_VaccineInfo info, bool isDark) {
    final bool isGiven = _isVaccineGiven(info.id);
    final String statusText = isGiven ? 'Completed' : info.defaultStatus;
    final Color statusColor = isGiven
        ? (isDark ? const Color(0xFF4ADE80) : Brand.green)
        : (info.defaultStatus == 'Due Soon' ? (isDark ? const Color(0xFFFBBF24) : Brand.amber) : (isDark ? const Color(0xFF4ADE80) : Brand.green));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.vaccines_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    if (!AppLanguage.isEnglish) ...[
                      const SizedBox(height: 1),
                      Text(
                        info.marathiName,
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.25 : 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            info.diseaseDescription,
            style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink, height: 1.3),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Brand.cream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              children: [
                _buildInfoRow('Frequency', info.frequency, isDark),
                const SizedBox(height: 4),
                _buildInfoRow('Best Time', info.recommendedTime, isDark),
                const SizedBox(height: 4),
                _buildInfoRow('Dose & Route', info.doseRoute, isDark),
                const SizedBox(height: 4),
                _buildInfoRow('Next Due', isGiven ? 'Next cycle scheduled' : info.nextDueDate, isDark),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: isGiven ? (isDark ? Brand.darkBorder : Brand.border) : (isDark ? const Color(0xFF86EFAC) : Brand.green)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              icon: Icon(
                isGiven ? Icons.check_circle_rounded : Icons.edit_calendar_rounded,
                size: 16,
                color: isGiven ? (isDark ? const Color(0xFF4ADE80) : Brand.green) : (isDark ? const Color(0xFF86EFAC) : Brand.forest),
              ),
              label: Text(
                isGiven
                    ? AppLanguage.tr(en: 'Given', mr: 'Given (नोंद झाली)')
                    : AppLanguage.tr(en: 'Mark as Given', mr: 'Mark as Given (नोंद करा)'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isGiven ? (isDark ? const Color(0xFF4ADE80) : Brand.green) : (isDark ? const Color(0xFF86EFAC) : Brand.forest),
                ),
              ),
              onPressed: () => _openRecordVaccineSheet(context, defaultName: info.name),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 11, color: isDark ? Colors.white : Brand.forest, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(bool isDark) {
    final vaccineActivities = _currentAnimal.activities
        .where((a) => a.type == ActivityType.vaccine)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history_rounded, size: 20, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppLanguage.tr(en: 'Vaccination History', mr: 'Vaccination History (मागील नोंदी)'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (vaccineActivities.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Center(
              child: Text(
                'No past vaccination records logged yet.\nTap "Record Vaccination" below to add.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.4),
              ),
            ),
          )
        else
          ...vaccineActivities.map(
            (act) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: isDark ? const Color(0xFF4ADE80) : Brand.green, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Administered: ${act.date}',
                          style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      act.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF4ADE80) : Brand.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openRecordVaccineSheet(BuildContext context, {String? defaultName}) {
    final vaccineList = [
      'FMD (Foot & Mouth Disease)',
      'HS (Hemorrhagic Septicemia)',
      'BQ (Black Quarter)',
      'Brucellosis (Strain 19)',
      'Theileriosis / Anthrax',
      'Lumpy Skin Disease (LSD)',
      'Rabies Vaccine',
    ];

    String selectedVaccine = defaultName ?? vaccineList.first;
    if (!vaccineList.contains(selectedVaccine)) {
      selectedVaccine = vaccineList.first;
    }

    final dateCtrl = TextEditingController(text: 'Today (${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year})');
    final vetCtrl = TextEditingController(text: 'Government Veterinary Dispensary');
    final batchCtrl = TextEditingController(text: 'BAT-2026-${DateTime.now().millisecond}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              color: isDark ? Brand.darkCard : Colors.white,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkBorder : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Record Vaccination for ${_currentAnimal.name}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter vaccine administration details to update animal health passport.',
                      style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLanguage.tr(en: 'Select Vaccine', mr: 'Select Vaccine (लस निवडा)'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedVaccine,
                      dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Brand.ink),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: vaccineList
                          .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text(
                                  AppLanguage.isEnglish ? AppLanguage.clean(v) : v,
                                  style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Brand.ink),
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedVaccine = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppLanguage.tr(en: 'Date Administered', mr: 'Date Administered (तारीख)'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: dateCtrl,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppLanguage.tr(en: 'Administered By / Vet', mr: 'Administered By / Vet (डॉक्टर / संस्था)'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: vetCtrl,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 18, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppLanguage.tr(en: 'Batch No. (Optional)', mr: 'Batch No. (बॅच नंबर - पर्यायी)'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: batchCtrl,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        prefixIcon: Icon(Icons.qr_code_rounded, size: 18, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? const Color(0xFF065F46) : Brand.forest,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final shortName = selectedVaccine.split('(').first.trim();
                          AnimalsController().recordVaccination(
                            _currentAnimal.id,
                            vaccineName: shortName,
                            date: dateCtrl.text.trim(),
                          );
                          Navigator.pop(ctx);
                          _refreshAnimal();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Brand.forest,
                              content: Text('Vaccination ($shortName) successfully recorded for ${_currentAnimal.name}!'),
                            ),
                          );
                        },
                        child: Text(
                          AppLanguage.tr(en: 'Save Record', mr: 'Save Record (नोंद साठवा)'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
