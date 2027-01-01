import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_treatment_repository.dart';

class DewormingTrackerScreen extends StatefulWidget {
  const DewormingTrackerScreen({required this.animal, super.key});
  final Animal animal;

  @override
  State<DewormingTrackerScreen> createState() => _DewormingTrackerScreenState();
}

class _DewormerMed {
  final String name;
  final String marathiName;
  final double mgPerKg;
  final String administrationForm;
  final String route;
  final bool pregnancySafe;
  final String note;

  const _DewormerMed({
    required this.name,
    required this.marathiName,
    required this.mgPerKg,
    required this.administrationForm,
    required this.route,
    required this.pregnancySafe,
    required this.note,
  });
}

class _DewormingTrackerScreenState extends State<DewormingTrackerScreen> {
  late Animal _currentAnimal;
  late double _weightKg;
  int _selectedMedIndex = 0;
  final List<Map<String, Object?>> _serverDeworming = [];

  static const List<_DewormerMed> _medicines = [
    _DewormerMed(
      name: 'Fenbendazole (फेनबेंडाझोल)',
      marathiName: 'गर्भवतींसाठी सुरक्षित जंतनाशक',
      mgPerKg: 7.5,
      administrationForm: 'Bolus (3g) or Liquid Suspension (10%)',
      route: 'Oral (तोंडातून द्यावे)',
      pregnancySafe: true,
      note: '100% safe in all stages of pregnancy & lactation. Broad spectrum for stomach worms & lungworms.',
    ),
    _DewormerMed(
      name: 'Albendazole (अल्बेंडाझोल)',
      marathiName: 'सर्वसाधारण जंतनाशक गोळी/पातळ औषध',
      mgPerKg: 7.5,
      administrationForm: 'Bolus (1.5g / 3g) or Liquid (2.5%)',
      route: 'Oral (तोंडातून रिकाम्या पोटी)',
      pregnancySafe: false,
      note: 'Caution: Avoid during first 45 days of pregnancy. High efficacy against tapeworms & roundworms.',
    ),
    _DewormerMed(
      name: 'Ivermectin (आयव्हरमेक्टिन)',
      marathiName: 'बाह्य व अंतर्गत कीटक/गोचीड प्रतिबंधक',
      mgPerKg: 0.2,
      administrationForm: '1% Injectable solution (1 ml per 50 kg)',
      route: 'Subcutaneous injection (S/C)',
      pregnancySafe: true,
      note: 'Dual action: eliminates internal nematodes as well as external ticks, lice, and mange mites.',
    ),
    _DewormerMed(
      name: 'Oxyclozanide + Levamisole',
      marathiName: 'यकृतातील जंतांसाठी (लिव्हर फ्लूक)',
      mgPerKg: 10.0,
      administrationForm: 'Suspension / Bolus combination',
      route: 'Oral drenching',
      pregnancySafe: true,
      note: 'Specifically recommended post-monsoon for liver flukes (Fascioliasis) and amphistomes.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentAnimal = widget.animal;
    // Estimate baseline weight based on species
    if (_currentAnimal.species.toLowerCase().contains('buff')) {
      _weightKg = 450.0;
    } else if (_currentAnimal.species.toLowerCase().contains('goat') ||
        _currentAnimal.species.toLowerCase().contains('sheep')) {
      _weightKg = 40.0;
    } else {
      _weightKg = 350.0;
    }
    _loadServerDeworming();
  }

  Future<void> _loadServerDeworming() async {
    final backendId = _currentAnimal.backendId?.trim();
    if (backendId == null || backendId.isEmpty) return;
    try {
      final records = await BackendTreatmentRepository().getPreventiveRecords(
        backendId,
      );
      final raw = records['dewormingRecords'] ?? records['deworming'];
      if (!mounted || raw is! List) return;
      setState(() {
        _serverDeworming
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
    _loadServerDeworming();
  }

  String _calculateDoseText(_DewormerMed med) {
    if (med.name.contains('Ivermectin')) {
      final ml = (_weightKg / 50.0).toStringAsFixed(1);
      return AppLanguage.isEnglish
          ? '$ml ml Subcutaneous'
          : '$ml ml Subcutaneous (चामडीखाली)';
    }

    final totalMg = _weightKg * med.mgPerKg;
    if (totalMg >= 1000) {
      final grams = (totalMg / 1000).toStringAsFixed(1);
      final bolusCount = (totalMg / 3000).toStringAsFixed(1);
      return '$grams grams active ingredient (~$bolusCount bolus of 3g)';
    } else {
      return '${totalMg.round()} mg active ingredient';
    }
  }

  @override
  Widget build(BuildContext context) {
    final med = _medicines[_selectedMedIndex];
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deworming Tracker',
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
            tooltip: 'Record Deworming',
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            onPressed: () => _openRecordDewormingSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          // Animal identity strip
          _buildAnimalIdentityCard(),
          const SizedBox(height: 14),

          // Weight & Dosage Calculator Card
          _buildDosageCalculatorCard(med, isDark),
          const SizedBox(height: 18),

          // Quarterly Protocol Section
          Row(
            children: [
              Icon(Icons.event_repeat_rounded, size: 20, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quarterly Parasite Control Schedule',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Rotate active medicine every 3 months to prevent drug resistance.',
            style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
          ),
          const SizedBox(height: 12),

          _buildQuarterCard('Q1: Pre-Monsoon (June)', 'Eliminate dormant tapeworms & roundworms before lush grazing season.', 'Albendazole / Fenbendazole', true, isDark),
          const SizedBox(height: 8),
          _buildQuarterCard('Q2: Post-Monsoon (October)', 'Clear heavy snail-borne liver flukes & internal larvae after rains.', 'Oxyclozanide + Levamisole', false, isDark),
          const SizedBox(height: 8),
          _buildQuarterCard('Q3: Winter (January)', 'Eradicate intestinal worms & winter skin parasites.', 'Fenbendazole / Ivermectin', false, isDark),
          const SizedBox(height: 8),
          _buildQuarterCard('Q4: Summer (April)', 'Maintenance deworming and external fly/tick management.', 'Ivermectin S/C', false, isDark),

          const SizedBox(height: 20),

          // Deworming History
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
              icon: const Icon(Icons.medication_liquid_rounded, size: 20),
              label: Text(
                AppLanguage.tr(en: 'Record Deworming', mr: 'Record Deworming (जंतनाशक नोंदवा)'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              onPressed: () => _openRecordDewormingSheet(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimalIdentityCard() {
    final isDark = Brand.isDark(context);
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
            child: Icon(Icons.medication_liquid_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 26),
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
                        _currentAnimal.pregnancyStatus,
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
                  'Current Deworming: ${_currentAnimal.lastDeworming}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDosageCalculatorCard(_DewormerMed med, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.forest, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Weight-Based Dosage Calculator',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Animal Weight Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(AppLanguage.tr(en: 'Estimated Weight:', mr: 'Estimated Weight (वजन):'), style: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_weightKg.round()} kg',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _weightKg,
            min: 30,
            max: 650,
            divisions: 62,
            activeColor: isDark ? const Color(0xFF4ADE80) : Brand.green,
            inactiveColor: isDark ? Brand.darkBorder : Brand.border,
            onChanged: (val) {
              setState(() => _weightKg = val);
            },
          ),
          const SizedBox(height: 8),

          // Medicine Selector
          Text(AppLanguage.tr(en: 'Select Dewormer Medicine:', mr: 'Select Dewormer Medicine (औषध निवडा):'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Brand.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedMedIndex,
                dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                isExpanded: true,
                items: List.generate(_medicines.length, (i) {
                  return DropdownMenuItem(
                    value: i,
                    child: Text(
                      AppLanguage.isEnglish ? AppLanguage.clean(_medicines[i].name) : _medicines[i].name,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Brand.forest),
                    ),
                  );
                }),
                onChanged: (idx) {
                  if (idx != null) {
                    setState(() => _selectedMedIndex = idx);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Dosage Result Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Brand.pale,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.green.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Calculated Recommended Dose:',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (med.pregnancySafe)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF052e16) : Brand.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Pregnancy Safe ✓',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF4ADE80) : Colors.white),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Brand.danger,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Avoid 1st Trimester ⚠',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _calculateDoseText(med),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                ),
                const SizedBox(height: 4),
                Text(
                  'Route: ${AppLanguage.isEnglish ? AppLanguage.clean(med.route) : med.route} • Form: ${med.administrationForm}',
                  style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  med.note,
                  style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFFE2E8F0) : Brand.ink, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuarterCard(String quarter, String description, String medChoice, bool isCurrent, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent
            ? (isDark ? Brand.darkSurface : Brand.cream)
            : (isDark ? Brand.darkCard : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCurrent ? (isDark ? const Color(0xFF4ADE80) : Brand.green) : (isDark ? Brand.darkBorder : Brand.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCurrent ? (isDark ? const Color(0xFF065F46) : Brand.green) : (isDark ? Brand.darkPale : Brand.pale),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCurrent ? Icons.check_circle_rounded : Icons.schedule_rounded,
              color: isCurrent ? Colors.white : (isDark ? const Color(0xFF86EFAC) : Brand.forest),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        quarter,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF052e16) : Brand.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Current Cycle',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF4ADE80) : Brand.green),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(description, style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.3)),
                const SizedBox(height: 4),
                Text(
                  'Recommended: $medChoice',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(bool isDark) {
    final dewormingActivities = _currentAnimal.activities
        .where((a) => a.type == ActivityType.deworming)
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
                AppLanguage.tr(en: 'Deworming Log', mr: 'Deworming Log (मागील जंतनिर्मूलन)'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (dewormingActivities.isEmpty && _serverDeworming.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Center(
              child: Text(
                'No past deworming records logged yet.\nTap "Record Deworming" to log an administration.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted, height: 1.4),
              ),
            ),
          )
        else ...[
          ..._serverDeworming.map((row) {
            final med = (row['product'] ?? row['medicine_name'] ?? row['dewormer_name'] ?? 'Deworming').toString();
            final date = (row['administered_at'] ?? row['administered_date'] ?? row['given_date'] ?? '').toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, color: isDark ? const Color(0xFF4ADE80) : Brand.green, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(med, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: isDark ? Colors.white : Brand.forest)),
                        if (date.isNotEmpty) Text(date, style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          ...dewormingActivities.map(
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
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.white : Brand.forest),
                        ),
                        const SizedBox(height: 2),
                        Text('Date: ${act.date}', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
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
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF4ADE80) : Brand.green),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _openRecordDewormingSheet(BuildContext context) {
    String selected = _medicines[_selectedMedIndex].name.split('(').first.trim();
    final doseCtrl = TextEditingController(text: _calculateDoseText(_medicines[_selectedMedIndex]));
    final dateCtrl = TextEditingController(text: 'Today (${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year})');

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
                      'Record Deworming for ${_currentAnimal.name}',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                    ),
                    const SizedBox(height: 4),
                    Text('Save dosage details to maintain quarterly health schedule.', style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted)),
                    const SizedBox(height: 16),
                    Text(AppLanguage.tr(en: 'Medicine Used', mr: 'Medicine Used (औषध)'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selected,
                      dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Brand.ink),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: _medicines.map((m) {
                        final s = m.name.split('(').first.trim();
                        return DropdownMenuItem(value: s, child: Text(s, style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Brand.ink)));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selected = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(AppLanguage.tr(en: 'Dose Given', mr: 'Dose Given (प्रमाण)'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: doseCtrl,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        prefixIcon: Icon(Icons.science_rounded, size: 18, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(AppLanguage.tr(en: 'Date Administered', mr: 'Date Administered (तारीख)'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? const Color(0xFFE2E8F0) : Brand.forest)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: dateCtrl,
                      style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: isDark ? Brand.darkSurface : Brand.cream,
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18, color: isDark ? const Color(0xFF86EFAC) : Brand.forest),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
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
                          AnimalsController().recordDeworming(
                            _currentAnimal.id,
                            medicine: '$selected (${doseCtrl.text.trim()})',
                            date: dateCtrl.text.trim(),
                          );
                          Navigator.pop(ctx);
                          _refreshAnimal();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Brand.forest,
                              content: Text('Deworming ($selected) recorded for ${_currentAnimal.name}!'),
                            ),
                          );
                        },
                        child: Text(AppLanguage.tr(en: 'Save Record', mr: 'Save Record (नोंद साठवा)'), style: const TextStyle(fontWeight: FontWeight.w800)),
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
