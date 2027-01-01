import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Model/vet/vet_prescription_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_veterinary_repository.dart';
import '../../Services/backend_treatment_repository.dart';
import '../../Services/prescription_storage_service.dart';

/// Veterinary E-Prescription & Treatment Plan screen matching the clinical
/// card layout. Used by veterinarians to compose/edit, save as PDF, and send
/// directly into the Farmer Chat section, and by farmers to inspect and save
/// received prescriptions to device storage.
class VetPrescriptionScreen extends StatefulWidget {
  const VetPrescriptionScreen({
    required this.prescription,
    this.doctor,
    this.farmerLocation,
    this.isReadOnly = false,
    this.overrideStorageDirectory,
    super.key,
  });

  final VetPrescription prescription;
  final VetDoctor? doctor;
  final FarmerLocation? farmerLocation;
  final bool isReadOnly;
  final Directory? overrideStorageDirectory;

  @override
  State<VetPrescriptionScreen> createState() => _VetPrescriptionScreenState();
}

class _VetPrescriptionScreenState extends State<VetPrescriptionScreen> {
  int _selectedTabIndex = 0; // 0 = Prescription, 1 = Treatment Plan
  late VetPrescription _prescription;
  bool _isSaving = false;
  bool _isSending = false;
  SavedPrescriptionResult? _lastSavedResult;

  @override
  void initState() {
    super.initState();
    _prescription = widget.prescription;
  }

  VetDoctor _resolveDoctor() {
    if (widget.doctor != null) return widget.doctor!;
    final doctors = VetDoctorRegistry.instance.doctors;
    for (final d in doctors) {
      if (d.id == _prescription.doctorId) return d;
    }
    return doctors.first;
  }

  Future<void> _savePrescriptionToDevice() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final result = await PrescriptionStorageService.instance
          .savePrescriptionToDevice(
            _prescription,
            overrideDirectory: widget.overrideStorageDirectory,
          );
      if (!mounted) return;
      setState(() {
        _lastSavedResult = result;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Prescription saved to device storage (${result.folderLabel}/${result.fileName})',
            ),
            backgroundColor: Brand.forest,
            duration: const Duration(seconds: 5),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save prescription: $e'),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _sendPrescriptionToFarmer() async {
    if (_isSending) return;
    setState(() => _isSending = true);

    final targetDoctor = _resolveDoctor();
    final rxToSend = _prescription.copyWith(
      doctorId: targetDoctor.id,
      createdAt: DateTime.now(),
    );

    try {
      final vetRepo = BackendVeterinaryRepository();
      final existingDiagnoses = await vetRepo.getCaseDiagnoses(
        _prescription.caseId,
      );
      if (existingDiagnoses.isEmpty) {
        await vetRepo.diagnose(
          caseId: _prescription.caseId,
          clinicalFindings: _prescription.notes.isNotEmpty
              ? _prescription.notes.join('\n')
              : _prescription.condition,
          diagnosis: _prescription.condition.trim().isNotEmpty
              ? _prescription.condition.trim()
              : 'Veterinary clinical assessment',
          recommendations: _prescription.treatmentSteps.isNotEmpty
              ? _prescription.treatmentSteps
                    .map((s) => '${s.phase}: ${s.title}')
                    .join('\n')
              : null,
        );
      }

      final items = _prescription.medications
          .map(
            (item) => <String, String>{
              'medicineName': item.name,
              'dosage': item.dosage,
              'duration': item.duration,
              'instructions': item.instructions,
            },
          )
          .toList();
      await vetRepo.prescribe(
        caseId: _prescription.caseId,
        instructions: _prescription.notes.join('\n'),
        items: items,
      );

      String? treatmentWarning;
      try {
        await BackendTreatmentRepository().createTreatment(
          caseId: _prescription.caseId,
          diagnosis: _prescription.condition,
          treatmentPlan: _prescription.treatmentSteps
              .map((step) => '${step.phase}: ${step.title} - ${step.details}')
              .join('\n'),
        );
      } on BackendApiException catch (e) {
        treatmentWarning = e.message;
      }

      if (!mounted) return;
      setState(() {
        _prescription = rxToSend;
        _isSending = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              treatmentWarning == null
                  ? 'Prescription & treatment plan saved to the server.'
                  : 'Prescription saved, but treatment plan failed: $treatmentWarning',
            ),
            backgroundColor: treatmentWarning == null
                ? Brand.forest
                : Brand.amber,
            duration: const Duration(seconds: 4),
          ),
        );
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Prescription could not be recorded: $error')),
        );
      }
    }
  }

  void _showMedicationEditorDialog({int? editIndex, required bool isDark}) {
    final existing = editIndex != null
        ? _prescription.medications[editIndex]
        : null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final dosageCtrl = TextEditingController(text: existing?.dosage ?? '');
    final durationCtrl = TextEditingController(text: existing?.duration ?? '');
    final instrCtrl = TextEditingController(text: existing?.instructions ?? '');
    String tone = existing?.iconTone ?? 'blue';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          backgroundColor: isDark ? Brand.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            editIndex == null ? 'Add Medication' : 'Edit Medication',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  key: const Key('rx_med_name_field'),
                  controller: nameCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontSize: 13.5,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Medicine Name',
                    hintText: 'e.g. Inj. Meloxicam 5mg/ml',
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? Brand.darkCard : Brand.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('rx_med_dosage_field'),
                  controller: dosageCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontSize: 13.5,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Dosage & Frequency',
                    hintText: 'e.g. 1 tablet twice daily',
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? Brand.darkCard : Brand.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('rx_med_duration_field'),
                  controller: durationCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontSize: 13.5,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Duration',
                    hintText: 'e.g. 5 days',
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? Brand.darkCard : Brand.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: instrCtrl,
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.ink,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Administration Note (Optional)',
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? Brand.darkCard : Brand.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Category Color',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children:
                      [
                        ('blue', 'Antibiotic', const Color(0xFF2563EB)),
                        ('amber', 'Syrup/Topical', const Color(0xFFF59E0B)),
                        ('red', 'Mineral', const Color(0xFFEF4444)),
                        ('green', 'Supportive', Brand.green),
                      ].map((opt) {
                        final selected = tone == opt.$1;
                        return ChoiceChip(
                          label: Text(
                            opt.$2,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: selected,
                          onSelected: (_) => setDState(() => tone = opt.$1),
                          selectedColor: opt.$3.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? opt.$3
                                : (isDark ? Brand.darkText : Brand.ink),
                          ),
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            if (editIndex != null && _prescription.medications.length > 1)
              TextButton(
                onPressed: () {
                  final updated = List<VetMedicationItem>.from(
                    _prescription.medications,
                  )..removeAt(editIndex);
                  setState(
                    () => _prescription = _prescription.copyWith(
                      medications: updated,
                    ),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Remove',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              key: const Key('rx_med_save_dialog_btn'),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final dosage = dosageCtrl.text.trim();
                final duration = durationCtrl.text.trim();
                if (name.isEmpty || dosage.isEmpty || duration.isEmpty) return;

                final item = VetMedicationItem(
                  name: name,
                  dosage: dosage,
                  duration: duration,
                  iconTone: tone,
                  instructions: instrCtrl.text.trim(),
                );
                final updated = List<VetMedicationItem>.from(
                  _prescription.medications,
                );
                if (editIndex != null) {
                  updated[editIndex] = item;
                } else {
                  updated.add(item);
                }
                setState(
                  () => _prescription = _prescription.copyWith(
                    medications: updated,
                  ),
                );
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNotesDialog(bool isDark) {
    final notesCtrl = TextEditingController(
      text: _prescription.notes.join('\n'),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Edit Clinical Notes',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 17,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        content: TextField(
          key: const Key('rx_notes_dialog_field'),
          controller: notesCtrl,
          maxLines: 5,
          minLines: 3,
          style: TextStyle(
            color: isDark ? Colors.white : Brand.ink,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: 'Enter one instruction per line...',
            filled: true,
            fillColor: isDark ? Brand.darkCard : Brand.cream,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final lines = notesCtrl.text
                  .split('\n')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();
              if (lines.isNotEmpty) {
                setState(
                  () => _prescription = _prescription.copyWith(notes: lines),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Notes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF6F9F7),
      appBar: AppBar(
        backgroundColor: isDark ? Brand.darkBg : const Color(0xFFF6F9F7),
        elevation: 0,
        leading: BackButton(color: isDark ? Colors.white : Brand.ink),
        centerTitle: true,
        title: Text(
          widget.isReadOnly
              ? AppLanguage.t('Doctor E-Prescription')
              : AppLanguage.t('Write E-Prescription'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        actions: [
          if (!widget.isReadOnly)
            IconButton(
              key: const Key('rx_add_medicine_btn'),
              tooltip: 'Add Medication',
              icon: Icon(
                Icons.add_circle_outline_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              ),
              onPressed: () => _showMedicationEditorDialog(isDark: isDark),
            ),
        ],
      ),
      body: Column(
        children: [
          // Top Segmented Pill Tabs: Prescription | Treatment Plan (Matches Reference Image 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _pillTab(
                    key: const Key('prescription_tab_0'),
                    label: AppLanguage.t('Prescription'),
                    selected: _selectedTabIndex == 0,
                    isDark: isDark,
                    onTap: () => setState(() => _selectedTabIndex = 0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _pillTab(
                    key: const Key('prescription_tab_1'),
                    label: AppLanguage.t('Treatment Plan'),
                    selected: _selectedTabIndex == 1,
                    isDark: isDark,
                    onTap: () => setState(() => _selectedTabIndex = 1),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
              child: _selectedTabIndex == 0
                  ? _buildPrescriptionTab(isDark)
                  : _buildTreatmentPlanTab(isDark),
            ),
          ),

          // Bottom Action Buttons matching Reference Image 1
          _buildBottomActionDock(isDark),
        ],
      ),
    );
  }

  Widget _pillTab({
    required Key key,
    required String label,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? const Color(0xFF15803D) : Brand.forest)
              : (isDark ? Brand.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                : (isDark ? Brand.darkBorder : const Color(0xFFE2E8F0)),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Brand.forest.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: selected
                ? Colors.white
                : (isDark ? Brand.darkText : const Color(0xFF475569)),
          ),
        ),
      ),
    );
  }

  Widget _buildPrescriptionTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compact Case & Patient Meta Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF166534)
                  : Brand.green.withValues(alpha: 0.3),
            ),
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
                  '${_prescription.animalName} (${_prescription.animalTag}) • ${_prescription.farmerName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _prescription.id,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
            ],
          ),
        ),

        // Medication Cards (Matching Reference Image 1)
        ..._prescription.medications.asMap().entries.map((entry) {
          final idx = entry.key;
          final med = entry.value;
          return _buildMedicationCard(med, idx, isDark);
        }),

        if (!widget.isReadOnly)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 12),
            child: OutlinedButton.icon(
              key: const Key('rx_add_medicine_inline_btn'),
              onPressed: () => _showMedicationEditorDialog(isDark: isDark),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(
                AppLanguage.t('Add Medicine'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark
                    ? const Color(0xFF86EFAC)
                    : Brand.forest,
                side: BorderSide(
                  color: isDark
                      ? Brand.darkBorder
                      : Brand.green.withValues(alpha: 0.45),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

        const SizedBox(height: 6),

        // Notes Section (Matching Reference Image 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                AppLanguage.t('Notes'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.ink,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (!widget.isReadOnly)
              TextButton.icon(
                onPressed: () => _showEditNotesDialog(isDark),
                icon: Icon(
                  Icons.edit_note_rounded,
                  size: 17,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
                label: Text(
                  AppLanguage.t('Edit'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ..._prescription.notes.map(
          (note) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•  ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                  ),
                ),
                Expanded(
                  child: Text(
                    note,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Brand.darkText : const Color(0xFF334155),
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

  Widget _buildMedicationCard(VetMedicationItem med, int index, bool isDark) {
    final style = _iconStyleForTone(med.iconTone, isDark);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      child: Material(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.isReadOnly
              ? null
              : () => _showMedicationEditorDialog(
                  editIndex: index,
                  isDark: isDark,
                ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? Brand.darkBorder : const Color(0xFFE6ECE8),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: style.bg,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(style.icon, color: style.fg, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        med.dosage,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Brand.darkText
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        med.duration,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Brand.darkMuted
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!widget.isReadOnly)
                  Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ({Color bg, Color fg, IconData icon}) _iconStyleForTone(
    String tone,
    bool isDark,
  ) {
    switch (tone) {
      case 'amber':
        return (
          bg: isDark ? const Color(0xFF451A03) : const Color(0xFFFFF7ED),
          fg: const Color(0xFFF59E0B),
          icon: Icons.medical_information_rounded,
        );
      case 'red':
        return (
          bg: isDark ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2),
          fg: const Color(0xFFEF4444),
          icon: Icons.medication_rounded,
        );
      case 'green':
        return (
          bg: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
          fg: isDark ? const Color(0xFF86EFAC) : Brand.green,
          icon: Icons.vaccines_rounded,
        );
      case 'blue':
      default:
        return (
          bg: isDark ? const Color(0xFF172554) : const Color(0xFFEFF6FF),
          fg: const Color(0xFF2563EB),
          icon: Icons.assignment_rounded,
        );
    }
  }

  Widget _buildTreatmentPlanTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Clinical Summary Header
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Diagnosis & Clinical Plan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _prescription.condition,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Prescribed by ${_prescription.doctorName} (${_prescription.doctorQualification})',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Text(
          AppLanguage.t('Step-by-Step Recovery Timeline'),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 10),

        ..._prescription.treatmentSteps.map(
          (step) => Container(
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkPale : Brand.pale,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    step.phase,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.details,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: isDark ? Brand.darkText : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // Withdrawal Advisory Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF451A03).withValues(alpha: 0.45)
                : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Brand.amber.withValues(alpha: 0.45)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Brand.amber,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLanguage.t('Milk & Meat Withdrawal Advisory'),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF92400E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _prescription.withdrawalAdvisory,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: isDark
                            ? Brand.darkText
                            : const Color(0xFF78350F),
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

  Widget _buildBottomActionDock(bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.of(context).padding.bottom + 14,
      ),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_lastSavedResult != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Brand.green.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Saved on device: ${_lastSavedResult!.fileName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Primary Green CTA: Save Prescription (Saves PDF to Device Storage)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('prescription_save_btn'),
              onPressed: _isSaving ? null : _savePrescriptionToDevice,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFF15803D) : Brand.green,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      AppLanguage.t('Save Prescription'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
            ),
          ),

          // Secondary Outlined CTA: Send to Farmer (Delivers into Farmer Chat)
          if (!widget.isReadOnly) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('prescription_send_to_farmer_btn'),
                onPressed: _isSending ? null : _sendPrescriptionToFarmer,
                icon: _isSending
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isDark
                              ? const Color(0xFF86EFAC)
                              : Brand.forest,
                        ),
                      )
                    : Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 19,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                label: Text(
                  AppLanguage.t('Record Prescription'),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: isDark ? Brand.darkCard : Colors.white,
                  side: BorderSide(
                    color: isDark ? Brand.darkBorder : const Color(0xFFDDE5DF),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
