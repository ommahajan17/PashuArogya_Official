import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/animals/farmer_buyer.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_livestock_repository.dart';
import '../health/health_timeline_screen.dart';
import '../vet/vet_consult_screen.dart';

class AnimalProfileScreen extends StatefulWidget {
  const AnimalProfileScreen({
    required this.animal,
    this.isDoctorView = false,
    this.isGoshalaView = false,
    super.key,
  });
  final Animal animal;
  final bool isDoctorView;
  final bool isGoshalaView;

  @override
  State<AnimalProfileScreen> createState() => _AnimalProfileScreenState();
}

class _AnimalProfileScreenState extends State<AnimalProfileScreen> {
  final controller = AnimalsController();

  bool get isDoctor => widget.isDoctorView || AppState.isVeterinarian;
  bool get isGoshala => !isDoctor && (widget.isGoshalaView || AppState.isGoshala);

  Animal get activeAnimal =>
      controller.findById(widget.animal.id) ?? widget.animal;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  // --- Modal: Edit Animal Details ---
  void _openEditModal() {
    if (isDoctor || isGoshala) {
      _showBasicInfo(context);
      return;
    }
    final animal = activeAnimal;
    final nameCtrl = TextEditingController(text: animal.name);
    final ageCtrl = TextEditingController(
      text: animal.age.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final tagCtrl = TextEditingController(text: animal.tagNumber ?? '');
    final breedCtrl = TextEditingController(text: animal.breed);
    final milkCtrl = TextEditingController(
      text: animal.dailyMilk > 0 ? animal.dailyMilk.toStringAsFixed(1) : '8.0',
    );
    final calvesCtrl = TextEditingController(text: animal.calvesRecords);
    final notesCtrl = TextEditingController(text: animal.notes);

    String selectedSpecies = animal.species;
    String selectedGender = animal.gender;
    int calvingCount = animal.calvingCount;
    String lactationStage = animal.lactationStage;
    String status = animal.status;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) {
          final isDark = Brand.isDark(ctx);
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.90,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Update ${animal.name}'s Details",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Brand.muted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                const SizedBox(height: 14),

                // Name
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: AppLanguage.tr(en: 'Animal Name *', mr: 'जनावराचे नाव *'),
                    prefixIcon: const Icon(Icons.pets_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 12),

                // Species & Breed
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedSpecies,
                        decoration: InputDecoration(labelText: AppLanguage.tr(en: 'Species', mr: 'प्रकार')),
                        items: ['Cow', 'Buffalo', 'Goat', 'Sheep']
                            .map((s) => DropdownMenuItem(value: s, child: Text(AppLanguage.isEnglish ? s : (s == 'Cow' ? 'गाय' : s == 'Buffalo' ? 'म्हैस' : s == 'Goat' ? 'शेळी' : 'मेंढी'))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setMState(() => selectedSpecies = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: breedCtrl,
                        decoration: InputDecoration(labelText: AppLanguage.tr(en: 'Breed', mr: 'जात')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Age & Gender
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: AppLanguage.tr(en: 'Age in Years', mr: 'वय (वर्षे)')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedGender,
                        decoration: InputDecoration(labelText: AppLanguage.tr(en: 'Gender', mr: 'लिंग')),
                        items: ['Female', 'Male']
                            .map((g) => DropdownMenuItem(value: g, child: Text(AppLanguage.isEnglish ? g : (g == 'Female' ? 'मादी' : 'नर'))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setMState(() => selectedGender = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Ear Tag
                TextField(
                  controller: tagCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ear Tag / Bharat Pashudhan RFID',
                    hintText: 'e.g. MH-12-84920',
                    prefixIcon: Icon(Icons.qr_code_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 14),

                // Calving Count & Parity
                if (selectedGender == 'Female') ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Brand.cream,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLanguage.tr(en: 'Calving Count', mr: 'वेतांची संख्या'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                  Text(
                                    'Number of times gave birth to calf',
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
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton.filled(
                                  onPressed: calvingCount > 0
                                      ? () => setMState(() => calvingCount--)
                                      : null,
                                  icon: const Icon(Icons.remove, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Brand.green,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(30, 30),
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    '$calvingCount',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                ),
                                IconButton.filled(
                                  onPressed: () => setMState(() => calvingCount++),
                                  icon: const Icon(Icons.add, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Brand.green,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(30, 30),
                                    padding: EdgeInsets.zero,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Children / Calves Details',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextField(
                          controller: calvesCtrl,
                          style: TextStyle(color: isDark ? Colors.white : Brand.ink, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'e.g. 1 female calf (18 mo), 1 male calf (4 mo)',
                            hintStyle: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted, fontSize: 13),
                            filled: true,
                            fillColor: isDark ? Brand.darkSurface : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daily Milk & Lactation Stage
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: milkCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Daily Milk (L)',
                            hintText: 'Liters/day',
                            prefixIcon: Icon(Icons.water_drop_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: ['Milking', 'Dry', 'Pregnant', 'Heifer'].firstWhere(
                            (s) => lactationStage.toLowerCase().startsWith(s.toLowerCase()),
                            orElse: () => 'Milking',
                          ),
                          decoration: InputDecoration(
                            labelText: AppLanguage.tr(en: 'Lactation Stage', mr: 'दुग्ध अवस्था'),
                          ),
                          items: ['Milking', 'Dry', 'Pregnant', 'Heifer']
                              .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      AppLanguage.isEnglish
                                          ? s
                                          : switch (s) {
                                              'Dry' => 'Dry (आटलेली)',
                                              'Pregnant' => 'Pregnant (गाभण)',
                                              'Heifer' => 'Heifer (कालवड)',
                                              _ => s,
                                            },
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setMState(() => lactationStage = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // Health Status
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Health Status'),
                  items: ['Healthy', 'Needs Attention', 'Under Treatment']
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setMState(() => status = v);
                  },
                ),
                const SizedBox(height: 12),

                // Notes
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Special Notes / Observations'),
                ),
                const SizedBox(height: 22),

                ElevatedButton(
                  onPressed: () {
                    final enteredName = nameCtrl.text.trim();
                    if (enteredName.isEmpty) return;

                    final updated = animal.copyWith(
                      name: enteredName,
                      species: selectedSpecies,
                      breed: breedCtrl.text.trim().isEmpty ? animal.breed : breedCtrl.text.trim(),
                      age: ageCtrl.text.trim().isEmpty ? animal.age : '${ageCtrl.text.trim()} years',
                      gender: selectedGender,
                      tagNumber: tagCtrl.text.trim().isEmpty ? null : tagCtrl.text.trim(),
                      status: status,
                      dailyMilk: double.tryParse(milkCtrl.text.trim()) ?? animal.dailyMilk,
                      calvingCount: calvingCount,
                      calvesRecords: calvesCtrl.text.trim().isEmpty ? animal.calvesRecords : calvesCtrl.text.trim(),
                      lactationStage: lactationStage,
                      notes: notesCtrl.text.trim(),
                    );
                    controller.update(updated);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${updated.name}'s details updated successfully!"),
                        backgroundColor: Brand.forest,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Update Animal Details', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  // --- Modal: Add Vaccination Record ---
  void _openAddVaccinationModal() {
    if (isGoshala) {
      _showViewOnlyActivityHistory(
        context,
        title: 'Vaccination Records',
        subtitle: 'Previous vaccination history for ${activeAnimal.name}',
        type: ActivityType.vaccine,
        summaryLabel: 'Latest Vaccination',
        summaryValue: activeAnimal.lastVaccine,
        icon: Icons.vaccines_rounded,
        accentColor: Brand.green,
      );
      return;
    }
    final animal = activeAnimal;
    String selectedVaccine = 'FMD (लाळ-खुरकत)';
    final dateCtrl = TextEditingController(
      text: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );
    final dueCtrl = TextEditingController(text: 'After 6 months');
    final vetCtrl = TextEditingController(text: 'Govt. Veterinary Officer / Paravet');

    final vaccines = [
      'FMD (लाळ-खुरकत)',
      'HS & BQ (घटसर्प व फऱ्या)',
      'Anthrax (काळपुळी)',
      'Brucellosis (ब्रुसेलोसिस)',
      'Theileriosis (थायलेरियासिस)',
      'Lumpy Skin Disease (लम्पी त्वचा रोग)',
      'Rabies (रेबीज)',
      'Enterotoxaemia (ईटी - शेळी/मेंढी)',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Log Vaccination Record',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
              ),
              Text(
                'Add verified vaccination dose for ${animal.name}',
                style: const TextStyle(fontSize: 12, color: Brand.muted),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedVaccine,
                decoration: InputDecoration(
                  labelText: AppLanguage.tr(en: 'Vaccine Name', mr: 'लस (Vaccine Name)'),
                  prefixIcon: const Icon(Icons.vaccines_outlined, color: Brand.green),
                ),
                items: vaccines
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text(
                            AppLanguage.isEnglish ? AppLanguage.clean(v) : v,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setMState(() => selectedVaccine = v);
                },
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Date Administered',
                        prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: dueCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Next Booster Due',
                        prefixIcon: Icon(Icons.schedule_outlined, color: Brand.green),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                controller: vetCtrl,
                decoration: const InputDecoration(
                  labelText: 'Administered By / Doctor',
                  prefixIcon: Icon(Icons.medical_services_outlined, color: Brand.green),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: () {
                  controller.recordVaccination(
                    animal.id,
                    vaccineName: AppLanguage.clean(selectedVaccine),
                    date: dateCtrl.text.trim(),
                    nextDue: dueCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Vaccination for ${AppLanguage.clean(selectedVaccine)} recorded!'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Vaccination Record', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Modal: Add Deworming Log ---
  void _openAddDewormingModal() {
    if (isGoshala) {
      _showViewOnlyActivityHistory(
        context,
        title: 'Deworming Records',
        subtitle: 'Previous deworming history for ${activeAnimal.name}',
        type: ActivityType.deworming,
        summaryLabel: 'Latest Deworming',
        summaryValue: activeAnimal.lastDeworming,
        icon: Icons.medication_liquid_rounded,
        accentColor: const Color(0xFF2563EB),
      );
      return;
    }
    final animal = activeAnimal;
    String selectedMed = 'Albendazole (अल्बेंडाझोल)';
    final dateCtrl = TextEditingController(
      text: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );
    final dosageCtrl = TextEditingController(text: '3000 mg Bolus (1 bolus)');

    final medicines = [
      'Albendazole (अल्बेंडाझोल)',
      'Fenbendazole (फेनबेंडाझोल)',
      'Ivermectin (आयव्हरमेक्टिन)',
      'Oxyclozanide + Levamisole',
      'Closantel (क्लोसांटेल)',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Log Deworming Treatment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
              ),
              Text(
                'Record parasite deworming dose for ${animal.name}',
                style: const TextStyle(fontSize: 12, color: Brand.muted),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedMed,
                decoration: InputDecoration(
                  labelText: AppLanguage.tr(en: 'Anthelmintic Medicine', mr: 'जंतनाशक औषध (Medicine)'),
                  prefixIcon: const Icon(Icons.medication_outlined, color: Brand.green),
                ),
                items: medicines
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            AppLanguage.isEnglish ? AppLanguage.clean(m) : m,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setMState(() => selectedMed = v);
                },
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Date Given',
                        prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: dosageCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Dosage Given',
                        prefixIcon: Icon(Icons.scale_outlined, color: Brand.green),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: () {
                  controller.recordDeworming(
                    animal.id,
                    medicine: AppLanguage.clean(selectedMed),
                    date: dateCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Deworming recorded for ${animal.name}!'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Deworming Log', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Modal: Record Daily Milk Yield ---
  void _openRecordMilkModal() {
    if (isDoctor || isGoshala) {
      _showViewOnlyMilkHistory(context);
      return;
    }
    final animal = activeAnimal;
    final morningCtrl = TextEditingController(text: '5.5');
    final eveningCtrl = TextEditingController(text: '4.5');
    final fatCtrl = TextEditingController(text: '4.2');
    final dateCtrl = TextEditingController(
      text: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Record Daily Milk Yield',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
            ),
            Text(
              'Log morning and evening milk production for ${animal.name}',
              style: const TextStyle(fontSize: 12, color: Brand.muted),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(
                labelText: 'Recording Date',
                prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: morningCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Morning (Liters)',
                      hintText: 'e.g. 5.5',
                      prefixIcon: Icon(Icons.wb_sunny_outlined, color: Color(0xFFD97706)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: eveningCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Evening (Liters)',
                      hintText: 'e.g. 4.5',
                      prefixIcon: Icon(Icons.nightlight_outlined, color: Color(0xFF2563EB)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: fatCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Fat % (Optional)',
                hintText: 'e.g. 4.2',
                prefixIcon: Icon(Icons.water_drop_outlined, color: Brand.green),
              ),
            ),
            const SizedBox(height: 22),

            ElevatedButton(
              onPressed: () async {
                final m = double.tryParse(morningCtrl.text.trim()) ?? 0.0;
                final e = double.tryParse(eveningCtrl.text.trim()) ?? 0.0;
                final f = double.tryParse(fatCtrl.text.trim());
                final now = DateTime.now();
                final isoDate =
                    '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

                final backendId = animal.backendId?.trim();
                if (backendId != null && backendId.isNotEmpty) {
                  try {
                    await BackendLivestockRepository().saveMilk(
                      animalId: backendId,
                      recordDate: isoDate,
                      morningQuantity: m,
                      eveningQuantity: e,
                      fatPercentage: f,
                      snfPercentage: null,
                    );
                  } on BackendApiException catch (error) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error.message)),
                    );
                    return;
                  } catch (_) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save milk record to server.'),
                      ),
                    );
                    return;
                  }
                }

                controller.recordMilk(
                  animal.id,
                  morningYield: m,
                  eveningYield: e,
                  date: dateCtrl.text.trim(),
                  fatPercent: f,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Milk recorded: ${(m + e).toStringAsFixed(1)} Liters total for ${animal.name}.',
                    ),
                    backgroundColor: Brand.forest,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Brand.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Save Milk Production Log', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }

  // --- Modal: Log New Calving & Calf ---
  void _openAddCalvingModal() {
    if (isDoctor || isGoshala) {
      _showViewOnlyCalvingHistory(context);
      return;
    }
    final animal = activeAnimal;
    final calfNameCtrl = TextEditingController(text: 'Calf ${animal.calvingCount + 1}');
    final dateCtrl = TextEditingController(
      text: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );
    String calfGender = 'Female';
    String deliveryType = 'Normal Unassisted Delivery';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Log Calving Birth & New Calf',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
              ),
              Text(
                AppLanguage.tr(
                  en: 'Record new calf birth for ${animal.name}',
                  mr: 'Record new calf birth for ${animal.name} (वेतांची नोंद)',
                ),
                style: const TextStyle(fontSize: 12, color: Brand.muted),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: calfNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Calf Name / Identification',
                  hintText: 'e.g. Ganga, Chhotee, Calf #3',
                  prefixIcon: Icon(Icons.child_care_rounded, color: Brand.green),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: calfGender,
                      decoration: const InputDecoration(labelText: 'Calf Gender'),
                      items: ['Female', 'Male']
                          .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text(AppLanguage.isEnglish
                                    ? g
                                    : (g == 'Female' ? 'Female (कालवड)' : 'Male (गोऱ्हा)')),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setMState(() => calfGender = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Birth Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: deliveryType,
                decoration: InputDecoration(
                  labelText: AppLanguage.tr(en: 'Delivery Type', mr: 'Delivery Type (प्रसूती)'),
                ),
                items: [
                  'Normal Unassisted Delivery',
                  'Assisted by Veterinary Paravet',
                  'Veterinary C-Section',
                ].map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) {
                  if (v != null) setMState(() => deliveryType = v);
                },
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: () {
                  controller.recordCalving(
                    animal.id,
                    calfGender: calfGender,
                    calfName: calfNameCtrl.text.trim().isEmpty ? 'Newborn Calf' : calfNameCtrl.text.trim(),
                    date: dateCtrl.text.trim(),
                    calfHealth: 'Healthy',
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Calving logged! ${animal.name} is now on calving #${animal.calvingCount + 1}.'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Calving & Increment Parity', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Farmer View: View Verified Veterinary Doctor Records ---
  void _showFarmerDoctorRecordsModal(BuildContext context) {
    final animal = activeAnimal;
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Brand.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Veterinary Doctor Records',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLanguage.tr(
                            en: 'Official medical history for ${animal.name}',
                            mr: 'Official medical history for ${animal.name} (पशुवैद्यकीय नोंदी)',
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded, color: Brand.green, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Farmer Read-Only View • Official records recorded by licensed veterinarians.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Expanded(
              child: animal.vetRecords.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Brand.green.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.medical_services_outlined, size: 28, color: Brand.green),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Doctor Records Yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'When a visiting veterinary doctor examines your animal and prescribes medication, their official clinical record will appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const VetConsultScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.call_rounded, size: 16),
                            label: const Text('Request Vet Consultation / Visit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Brand.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: animal.vetRecords.length,
                      itemBuilder: (ctx, idx) {
                        final vr = animal.vetRecords[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkCard : Brand.cream,
                            borderRadius: BorderRadius.circular(16),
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
                                      vr.diagnosis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    vr.date,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? Brand.darkMuted : Brand.muted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${vr.doctorName}${vr.doctorRegNo != null && vr.doctorRegNo!.isNotEmpty ? ' (Reg: ${vr.doctorRegNo})' : ''}',
                                style: const TextStyle(fontSize: 12, color: Brand.green, fontWeight: FontWeight.w700),
                              ),
                              if (vr.clinicOrHospital != null && vr.clinicOrHospital!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  vr.clinicOrHospital!,
                                  style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark ? Brand.darkSurface : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Prescription (Rx):',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      vr.treatment,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        height: 1.35,
                                        color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (vr.followUpDate != null && vr.followUpDate!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.event_repeat_rounded,
                                      size: 14,
                                      color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Next Follow-up Due: ${vr.followUpDate}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    },
  );
}

  // --- Modal: Veterinary Doctor Examination & Prescription ---
  void _openAddHealthModal() {
    if (!isDoctor) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Access Restricted: Veterinary doctor records can only be recorded by certified veterinary doctors.',
          ),
          backgroundColor: Brand.forest,
        ),
      );
      return;
    }
    final animal = activeAnimal;
    final conditionCtrl = TextEditingController();
    final docCtrl = TextEditingController(
      text: AppState.instance.displayName?.trim() ?? '',
    );
    final regNoCtrl = TextEditingController();
    final clinicCtrl = TextEditingController();
    final symptomsCtrl = TextEditingController();
    final treatmentCtrl = TextEditingController();
    final followUpCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );
    String status = animal.status;

    // Common veterinary diagnoses for quick tap
    final commonDiagnoses = [
      'Routine Health Check / Fitness',
      'Sub-clinical Mastitis (स्तनदाह)',
      'Pyrexia / High Fever (ताप)',
      'Foot & Mouth Disease (FMD)',
      'Ruminal Acidosis / Bloat (अपचन / पोटफुगी)',
      'Theileriosis / Tick Fever (गोचीड ताप)',
      'Post-Calving Metritis / Care',
      'Lumpy Skin Disease (लम्पी त्वचा रोग)',
      'Wound / Injury Dressings',
      'Nutritional / Mineral Deficiency',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) {
          final isDark = Brand.isDark(ctx);
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.90,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Veterinary Doctor Examination',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Brand.muted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    'Record official medical examination, diagnosis, and prescription for ${animal.name}',
                    style: const TextStyle(fontSize: 12, color: Brand.muted),
                  ),
                  const SizedBox(height: 16),

                  // Doctor Information Header Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, color: Brand.green, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Authenticated Veterinary Record — permanently stored in Digital Health Passport.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),

                // Doctor Name & Reg No
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: TextField(
                        controller: docCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Attending Doctor Name *',
                          hintText: 'e.g. Dr. Ajay Patil (BVSc)',
                          prefixIcon: Icon(Icons.medical_services_outlined, color: Brand.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: TextField(
                        controller: regNoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'VCI / State Reg No.',
                          hintText: 'e.g. MSVC-18492',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Dispensary / Hospital & Date
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: clinicCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Veterinary Clinic / Dispensary',
                          hintText: 'e.g. Taluka Vet Dispensary',
                          prefixIcon: Icon(Icons.location_city_outlined, color: Brand.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: dateCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Checkup Date',
                          prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Clinical Diagnosis
                TextField(
                  controller: conditionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clinical Diagnosis / Health Event *',
                    hintText: 'Enter doctor diagnosis or pick below',
                    prefixIcon: Icon(Icons.healing_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 8),

                // Quick Diagnosis Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: commonDiagnoses.map((d) {
                      final displayLabel = AppLanguage.isEnglish ? AppLanguage.clean(d) : d;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(displayLabel, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            conditionCtrl.text = displayLabel;
                            setMState(() {});
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Observed Symptoms & Vitals
                TextField(
                  controller: symptomsCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Symptoms & Vitals Observed',
                    hintText: 'e.g. Temp: 104.2°F, Swollen udder quarter, Reduced rumination',
                    prefixIcon: Icon(Icons.thermostat_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 12),

                // Prescribed Treatment & Medicines
                TextField(
                  controller: treatmentCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Prescribed Treatment / Medication & Route *',
                    hintText: 'e.g. Inj. Intacef Tazo 4.5g IM x 3 days, Inj. Melonex 15ml, Bolus Bioboost',
                    prefixIcon: Icon(Icons.receipt_long_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 12),

                // Follow up date & Animal Status
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: followUpCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Next Follow-up Date',
                          hintText: 'e.g. 30/10/2026',
                          prefixIcon: Icon(Icons.event_repeat_outlined, color: Brand.green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(labelText: 'Health Status'),
                        items: ['Healthy', 'Needs Attention', 'Under Treatment']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setMState(() => status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Doctor Advice / Notes
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Doctor Advice & Diet Instructions',
                    hintText: 'e.g. Isolate animal, clean teat dipping with iodine, dry bedding',
                    prefixIcon: Icon(Icons.note_alt_outlined, color: Brand.green),
                  ),
                ),
                const SizedBox(height: 22),

                ElevatedButton(
                  onPressed: () {
                    final enteredDoc = docCtrl.text.trim();
                    final enteredCondition = conditionCtrl.text.trim();
                    final enteredTreatment = treatmentCtrl.text.trim();

                    if (enteredDoc.isEmpty || enteredCondition.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter Attending Doctor Name and Diagnosis'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    controller.recordVeterinaryCheckup(
                      animal.id,
                      doctorName: enteredDoc,
                      doctorRegNo: regNoCtrl.text.trim().isEmpty ? null : regNoCtrl.text.trim(),
                      clinicOrHospital: clinicCtrl.text.trim().isEmpty ? null : clinicCtrl.text.trim(),
                      diagnosis: enteredCondition,
                      symptoms: symptomsCtrl.text.trim().isEmpty ? 'General clinical evaluation' : symptomsCtrl.text.trim(),
                      treatment: enteredTreatment.isEmpty ? 'Advice & observation' : enteredTreatment,
                      date: dateCtrl.text.trim(),
                      followUpDate: followUpCtrl.text.trim().isEmpty ? null : followUpCtrl.text.trim(),
                      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                      animalStatus: status,
                    );

                    Navigator.pop(ctx);
                    if (mounted) setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Veterinary health record certified and saved for ${animal.name}!'),
                        backgroundColor: Brand.forest,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Save Official Veterinary Record', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  // --- Doctor Medical Records: Edit Existing Veterinary Checkup ---
  void _openEditHealthModal(VetHealthRecord record) {
    final animal = activeAnimal;
    final conditionCtrl = TextEditingController(text: record.diagnosis);
    final docCtrl = TextEditingController(text: record.doctorName);
    final regNoCtrl = TextEditingController(text: record.doctorRegNo ?? '');
    final clinicCtrl = TextEditingController(text: record.clinicOrHospital ?? '');
    final symptomsCtrl = TextEditingController(text: record.symptoms);
    final treatmentCtrl = TextEditingController(text: record.treatment);
    final followUpCtrl = TextEditingController(text: record.followUpDate ?? '');
    final notesCtrl = TextEditingController(text: record.notes ?? '');
    final dateCtrl = TextEditingController(text: record.date);
    String status = animal.status;

    final commonDiagnoses = [
      'Routine Health Check / Fitness',
      'Sub-clinical Mastitis (स्तनदाह)',
      'Pyrexia / High Fever (ताप)',
      'Foot & Mouth Disease (FMD)',
      'Ruminal Acidosis / Bloat (अपचन / पोटफुगी)',
      'Theileriosis / Tick Fever (गोचीड ताप)',
      'Post-Calving Metritis / Care',
      'Lumpy Skin Disease (लम्पी त्वचा रोग)',
      'Wound / Injury Dressings',
      'Nutritional / Mineral Deficiency',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) {
          final isDark = Brand.isDark(ctx);
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.90,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Update Veterinary Record',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Brand.muted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    'Modify clinical diagnosis, treatment or follow-up for ${animal.name}',
                    style: const TextStyle(fontSize: 12, color: Brand.muted),
                  ),
                  const SizedBox(height: 16),

                  // Doctor info
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: TextField(
                          controller: docCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Attending Doctor Name *',
                            prefixIcon: Icon(Icons.medical_services_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: TextField(
                          controller: regNoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'VCI / State Reg No.',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: clinicCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Veterinary Clinic / Dispensary',
                            prefixIcon: Icon(Icons.location_city_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: dateCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Checkup Date',
                            prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Clinical Diagnosis
                  TextField(
                    controller: conditionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Clinical Diagnosis / Health Event *',
                      prefixIcon: Icon(Icons.healing_outlined, color: Brand.green),
                    ),
                  ),
                  const SizedBox(height: 8),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: commonDiagnoses.map((d) {
                        final displayLabel = AppLanguage.isEnglish ? AppLanguage.clean(d) : d;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(displayLabel, style: const TextStyle(fontSize: 11)),
                            onPressed: () {
                              conditionCtrl.text = displayLabel;
                              setMState(() {});
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: symptomsCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Symptoms & Vitals Observed',
                      prefixIcon: Icon(Icons.thermostat_outlined, color: Brand.green),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: treatmentCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Prescribed Treatment / Medication & Route *',
                      prefixIcon: Icon(Icons.receipt_long_outlined, color: Brand.green),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: followUpCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Next Follow-up Date',
                            prefixIcon: Icon(Icons.event_repeat_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: const InputDecoration(labelText: 'Health Status'),
                          items: ['Healthy', 'Needs Attention', 'Under Treatment']
                              .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setMState(() => status = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Doctor Advice & Diet Instructions',
                      prefixIcon: Icon(Icons.note_alt_outlined, color: Brand.green),
                    ),
                  ),
                  const SizedBox(height: 22),

                  ElevatedButton(
                    onPressed: () {
                      final enteredDoc = docCtrl.text.trim();
                      final enteredCondition = conditionCtrl.text.trim();
                      final enteredTreatment = treatmentCtrl.text.trim();

                      if (enteredDoc.isEmpty || enteredCondition.isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter Attending Doctor Name and Diagnosis'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final updatedRecord = record.copyWith(
                        doctorName: enteredDoc,
                        doctorRegNo: regNoCtrl.text.trim().isEmpty ? null : regNoCtrl.text.trim(),
                        clinicOrHospital: clinicCtrl.text.trim().isEmpty ? null : clinicCtrl.text.trim(),
                        diagnosis: enteredCondition,
                        symptoms: symptomsCtrl.text.trim().isEmpty ? 'General clinical evaluation' : symptomsCtrl.text.trim(),
                        treatment: enteredTreatment.isEmpty ? 'Advice & observation' : enteredTreatment,
                        date: dateCtrl.text.trim(),
                        followUpDate: followUpCtrl.text.trim().isEmpty ? null : followUpCtrl.text.trim(),
                        notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                      );

                      controller.updateVeterinaryCheckup(
                        animal.id,
                        updatedRecord,
                        animalStatus: status,
                      );

                      Navigator.pop(ctx);
                      if (mounted) setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Veterinary medical record updated for ${animal.name}!'),
                          backgroundColor: Brand.forest,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Brand.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Update Veterinary Record', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Doctor Medical Records: Delete Veterinary Checkup ---
  void _confirmDeleteHealthRecord(String recordId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medical Record?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text(
          'Are you sure you want to permanently delete this veterinary clinical checkup record from the animal passport?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              controller.deleteVeterinaryCheckup(activeAnimal.id, recordId);
              Navigator.pop(ctx);
              if (mounted) setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Veterinary clinical record deleted.'),
                  backgroundColor: Brand.forest,
                ),
              );
            },
            child: const Text('Delete Record'),
          ),
        ],
      ),
    );
  }

  // --- Doctor Medical Records: Vaccination Management Sheet ---
  void _openVaccinationManagementSheet() {
    final isDark = Brand.isDark(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final currentAnimal = activeAnimal;
            final vaccineActivities = <MapEntry<int, AnimalActivity>>[];
            for (int i = 0; i < currentAnimal.activities.length; i++) {
              if (currentAnimal.activities[i].type == ActivityType.vaccine) {
                vaccineActivities.add(MapEntry(i, currentAnimal.activities[i]));
              }
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.82,
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vaccination Records',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Manage vaccinations for ${currentAnimal.name}',
                              style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openAddVaccinationModal();
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add Vaccine'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, color: Brand.green, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Doctor Clinical Access • You can add, edit, or delete vaccination doses.',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: vaccineActivities.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.vaccines_outlined, size: 40, color: Brand.green),
                                const SizedBox(height: 10),
                                Text(
                                  'No vaccination records logged yet',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _openAddVaccinationModal();
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                  label: const Text('Log First Vaccine Dose'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Brand.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: vaccineActivities.length,
                            itemBuilder: (c, idx) {
                              final entry = vaccineActivities[idx];
                              final actIndex = entry.key;
                              final act = entry.value;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark ? Brand.darkCard : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Brand.green.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.vaccines_rounded, color: Brand.green, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            act.title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: isDark ? Colors.white : Brand.forest,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Date: ${act.date}',
                                            style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.edit_note_rounded, color: Brand.green, size: 22),
                                      tooltip: 'Edit Vaccine Record',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _openEditVaccinationModal(actIndex, act);
                                      },
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                                      tooltip: 'Delete Vaccine Record',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _confirmDeleteActivity(actIndex, act.title, 'Vaccination');
                                      },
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
          },
        );
      },
    );
  }

  // --- Doctor Medical Records: Edit Vaccination Dose ---
  void _openEditVaccinationModal(int activityIndex, AnimalActivity activity) {
    final animal = activeAnimal;
    String rawTitle = activity.title.replaceFirst('Vaccination — ', '').trim();
    final vaccines = [
      'FMD (लाळ-खुरकत)',
      'HS & BQ (घटसर्प व फऱ्या)',
      'Anthrax (काळपुळी)',
      'Brucellosis (ब्रुसेलोसिस)',
      'Theileriosis (थायलेरियासिस)',
      'Lumpy Skin Disease (लम्पी त्वचा रोग)',
      'Rabies (रेबीज)',
      'Enterotoxaemia (ईटी - शेळी/मेंढी)',
    ];

    String selectedVaccine = vaccines.firstWhere(
      (v) => AppLanguage.clean(v).toLowerCase() == rawTitle.toLowerCase() || v.toLowerCase().contains(rawTitle.toLowerCase()),
      orElse: () => vaccines.first,
    );
    final dateCtrl = TextEditingController(text: activity.date);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Update Vaccination Record',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
              ),
              Text(
                'Modify vaccination details for ${animal.name}',
                style: const TextStyle(fontSize: 12, color: Brand.muted),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedVaccine,
                decoration: InputDecoration(
                  labelText: AppLanguage.tr(en: 'Vaccine Name', mr: 'लस (Vaccine Name)'),
                  prefixIcon: const Icon(Icons.vaccines_outlined, color: Brand.green),
                ),
                items: vaccines
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text(
                            AppLanguage.isEnglish ? AppLanguage.clean(v) : v,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setMState(() => selectedVaccine = v);
                },
              ),
              const SizedBox(height: 12),

              TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date Administered',
                  prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: () {
                  final vName = AppLanguage.clean(selectedVaccine);
                  controller.updateVaccination(
                    animal.id,
                    activityIndex: activityIndex,
                    vaccineName: vName,
                    date: dateCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  if (mounted) setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Vaccination record updated to $vName!'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Update Vaccination Record', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Doctor Medical Records: Deworming Management Sheet ---
  void _openDewormingManagementSheet() {
    final isDark = Brand.isDark(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final currentAnimal = activeAnimal;
            final dewormingActivities = <MapEntry<int, AnimalActivity>>[];
            for (int i = 0; i < currentAnimal.activities.length; i++) {
              if (currentAnimal.activities[i].type == ActivityType.deworming) {
                dewormingActivities.add(MapEntry(i, currentAnimal.activities[i]));
              }
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.82,
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deworming Records',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Manage parasite treatments for ${currentAnimal.name}',
                              style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openAddDewormingModal();
                        },
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('Add Deworming'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, color: Brand.green, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Doctor Clinical Access • You can add, edit, or delete deworming doses.',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: dewormingActivities.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.medication_outlined, size: 40, color: Brand.green),
                                const SizedBox(height: 10),
                                Text(
                                  'No deworming records logged yet',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _openAddDewormingModal();
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 16),
                                  label: const Text('Log First Deworming Dose'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Brand.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: dewormingActivities.length,
                            itemBuilder: (c, idx) {
                              final entry = dewormingActivities[idx];
                              final actIndex = entry.key;
                              final act = entry.value;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark ? Brand.darkCard : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.medication_liquid_rounded, color: Color(0xFF2563EB), size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            act.title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                              color: isDark ? Colors.white : Brand.forest,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Date: ${act.date}',
                                            style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.edit_note_rounded, color: Brand.green, size: 22),
                                      tooltip: 'Edit Deworming Record',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _openEditDewormingModal(actIndex, act);
                                      },
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                                      tooltip: 'Delete Deworming Record',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _confirmDeleteActivity(actIndex, act.title, 'Deworming');
                                      },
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
          },
        );
      },
    );
  }

  // --- Doctor Medical Records: Edit Deworming Dose ---
  void _openEditDewormingModal(int activityIndex, AnimalActivity activity) {
    final animal = activeAnimal;
    String rawTitle = activity.title.replaceFirst('Deworming — ', '').trim();
    final medicines = [
      'Albendazole (अल्बेंडाझोल)',
      'Fenbendazole (फेनबेंडाझोल)',
      'Ivermectin (आयव्हरमेक्टिन)',
      'Oxyclozanide + Levamisole',
      'Closantel (क्लोसांटेल)',
    ];

    String selectedMed = medicines.firstWhere(
      (m) => AppLanguage.clean(m).toLowerCase() == rawTitle.toLowerCase() || m.toLowerCase().contains(rawTitle.toLowerCase()),
      orElse: () => medicines.first,
    );
    final dateCtrl = TextEditingController(text: activity.date);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Update Deworming Record',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.forest),
              ),
              Text(
                'Modify anthelmintic medication details for ${animal.name}',
                style: const TextStyle(fontSize: 12, color: Brand.muted),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedMed,
                decoration: InputDecoration(
                  labelText: AppLanguage.tr(en: 'Anthelmintic Medicine', mr: 'जंतनाशक औषध (Medicine)'),
                  prefixIcon: const Icon(Icons.medication_outlined, color: Brand.green),
                ),
                items: medicines
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            AppLanguage.isEnglish ? AppLanguage.clean(m) : m,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setMState(() => selectedMed = v);
                },
              ),
              const SizedBox(height: 12),

              TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date Given',
                  prefixIcon: Icon(Icons.calendar_today_outlined, color: Brand.green),
                ),
              ),
              const SizedBox(height: 22),

              ElevatedButton(
                onPressed: () {
                  final medName = AppLanguage.clean(selectedMed);
                  controller.updateDeworming(
                    animal.id,
                    activityIndex: activityIndex,
                    medicine: medName,
                    date: dateCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  if (mounted) setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Deworming record updated to $medName!'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Update Deworming Record', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Doctor Medical Records: Delete Vaccination / Deworming Activity ---
  void _confirmDeleteActivity(int activityIndex, String title, String recordType) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $recordType Record?', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to delete this $recordType record:\n"$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              controller.deleteActivity(activeAnimal.id, activityIndex);
              Navigator.pop(ctx);
              if (mounted) setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$recordType record deleted.'),
                  backgroundColor: Brand.forest,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // --- View-Only: Calving History for Attending Doctor ---
  void _showViewOnlyCalvingHistory(BuildContext context) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    final calvings = animal.activities.where((a) => a.type == ActivityType.calving).toList();

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.75,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Brand.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calving & Reproduction History',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Farmer-managed reproduction logs for ${animal.name}',
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : Brand.pale,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: Brand.green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isGoshala
                          ? 'Previous Farm & Medical Record • View-Only for Goshala'
                          : 'Farmer Managed Production Data • View-Only for Veterinary Doctor',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Parity / Calvings',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${animal.calvingCount}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 28, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Lactation Stage',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          animal.lactationStage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Brand.green),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: calvings.isEmpty
                  ? Center(
                      child: Text(
                        animal.calvesRecords.isNotEmpty
                            ? animal.calvesRecords
                            : 'No specific calving entries logged by farmer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: calvings.length,
                      itemBuilder: (c, i) {
                        final act = calvings[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.child_care_rounded, color: Color(0xFFD97706), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(act.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest)),
                                    const SizedBox(height: 2),
                                    Text('Date: ${act.date}', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                                  ],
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
      ),
    );
  }

  // --- View-Only: Milk Production History for Attending Doctor ---
  void _showViewOnlyMilkHistory(BuildContext context) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    final milkLogs = animal.activities.where((a) => a.type == ActivityType.milk).toList();

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.75,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Brand.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Milk Production Records',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Farmer-managed daily milk yield for ${animal.name}',
                        style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : Brand.pale,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: Brand.green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isGoshala
                          ? 'Previous Farm & Medical Record • View-Only for Goshala'
                          : 'Farmer Managed Production Data • View-Only for Veterinary Doctor',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Current Daily Yield',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${animal.dailyMilk.toStringAsFixed(1)} L/day',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Brand.forest),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 28, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Lactation Status',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          animal.lactationStage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Brand.green),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: milkLogs.isEmpty
                  ? Center(
                      child: Text(
                        'No individual milk recording logs on file.',
                        style: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: milkLogs.length,
                      itemBuilder: (c, i) {
                        final act = milkLogs[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.water_drop_rounded, color: Brand.green, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(act.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest)),
                                    const SizedBox(height: 2),
                                    Text('Date: ${act.date}', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                                  ],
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
      ),
    );
  }

  // --- Goshala View-Only: Previous Medical Activity History (Vaccination / Deworming) ---
  void _showViewOnlyActivityHistory(
    BuildContext context, {
    required String title,
    required String subtitle,
    required ActivityType type,
    required String summaryLabel,
    required String summaryValue,
    required IconData icon,
    required Color accentColor,
  }) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    final records = animal.activities.where((a) => a.type == type).toList();

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.75,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkBorder : Brand.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : Brand.pale,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF166534)
                      : Brand.green.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.visibility_outlined, color: Brand.green, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Previous Medical Record • View-Only for Goshala',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summaryLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summaryValue,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: records.isEmpty
                  ? Center(
                      child: Text(
                        'No previous records logged yet.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final rec = records[idx];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkCard : Brand.cream,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: accentColor, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rec.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      rec.date,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark ? Brand.darkMuted : Brand.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  rec.status,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: accentColor,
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
      ),
    );
  }

  // --- Goshala Owner: Update Shelter Health Record Only ---
  Future<void> _openGoshalaHealthRecordSheet() async {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _GoshalaUpdateHealthRecordSheet(
        animal: animal,
        isDark: isDark,
      ),
    );

    if (result != null && mounted) {
      final newStatus = result['status'] ?? animal.status;
      final observation = result['observation'] ?? '';
      final dateLabel = result['date'] ?? 'Today';

      final updated = animal.copyWith(status: newStatus);
      controller.update(updated);
      controller.addActivity(
        animal.id,
        AnimalActivity(
          title: observation.isNotEmpty
              ? 'Health Record ($newStatus) — $observation'
              : 'Health Status Updated — $newStatus',
          date: dateLabel,
          status: newStatus,
          type: ActivityType.health,
        ),
      );

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Health record updated for ${animal.name}.',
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          "${animal.name}'s Profile",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Brand.forest,
        ),
        elevation: 0,
        actions: [
          if (!isDoctor && !isGoshala) ...[
            IconButton(
              icon: const Icon(Icons.handshake_rounded, color: Color(0xFFD97706)),
              onPressed: _openServerTransferRequestModal,
              tooltip: 'Request Animal Transfer',
            ),
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: isDark ? Colors.white : Brand.forest,
              ),
              onPressed: _openEditModal,
              tooltip: 'Update Animal Details',
            ),
          ],
          IconButton(
            icon: Icon(
              Icons.qr_code_2_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onPressed: () => _showQrDialog(context),
            tooltip: 'Animal ID & QR',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
        children: [
          // Animal Profile Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.cream,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/dashboard_reference.png',
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  animal.name,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: animal.isHealthy
                                      ? (isDark ? const Color(0xFF166534).withValues(alpha: 0.35) : Brand.green.withValues(alpha: 0.12))
                                      : (isDark ? const Color(0xFF92400E).withValues(alpha: 0.35) : Brand.amber.withValues(alpha: 0.15)),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  animal.status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: animal.isHealthy
                                        ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                        : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${animal.species} • ${animal.breed}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${animal.age} • ${animal.gender}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${animal.id}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                            ),
                          ),
                          if (animal.tagNumber != null && animal.tagNumber!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Tag: ${animal.tagNumber}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Secondary Badges Row: Calvings & Milk Yield
                Row(
                  children: [
                    if (animal.calvingCount > 0)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkSurface : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.child_care_rounded, size: 16, color: Color(0xFFD97706)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  AppLanguage.isEnglish
                                      ? '${animal.calvingCount} Calvings'
                                      : '${animal.calvingCount} वेत',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                    if (animal.dailyMilk > 0)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkSurface : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.water_drop_rounded, size: 16, color: Brand.green),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${animal.dailyMilk.toStringAsFixed(1)} L/day Milk',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                  ],
                ),
                const SizedBox(height: 12),

                // Action Buttons: Role-Specific Profile Controls
                Row(
                  children: [
                    Expanded(
                      child: isGoshala
                          ? ElevatedButton.icon(
                              key: const Key('goshala_update_health_record_btn'),
                              onPressed: _openGoshalaHealthRecordSheet,
                              icon: const Icon(Icons.health_and_safety_outlined, size: 17),
                              label: const Text('Update Health Record'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Brand.green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                minimumSize: const Size(0, 44),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : isDoctor
                              ? OutlinedButton.icon(
                                  onPressed: () => _showBasicInfo(context),
                                  icon: const Icon(Icons.visibility_outlined, size: 15),
                                  label: const Text('View Animal Details (Read-Only)'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isDark ? Colors.white : Brand.forest,
                                    side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    minimumSize: const Size(0, 42),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                  ),
                                )
                              : OutlinedButton.icon(
                                  onPressed: _openEditModal,
                                  icon: const Icon(Icons.edit_outlined, size: 15),
                                  label: const Text('Update Details'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isDark ? Colors.white : Brand.forest,
                                    side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    minimumSize: const Size(0, 42),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                  ),
                                ),
                    ),
                    if (!isDoctor && !isGoshala) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _openServerTransferRequestModal,
                          icon: const Icon(Icons.handshake_rounded, size: 16),
                          label: const Text('Request Transfer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD97706),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            minimumSize: const Size(0, 42),
                            textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Digital Health Passport Banner
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HealthTimelineScreen(animal: activeAnimal)),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Brand.forest, Brand.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Brand.forest.withValues(alpha: 0.15),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Digital Health Passport',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'View Complete Longitudinal Records & INAPH History',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),

          if (!isDoctor && !isGoshala) ...[
            const SizedBox(height: 14),
            // Request ownership transfer
            InkWell(
              onTap: _openServerTransferRequestModal,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? const Color(0xFFD97706).withValues(alpha: 0.4) : const Color(0xFFFDE68A),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.handshake_rounded,
                        color: Color(0xFFD97706),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Request Animal Ownership Transfer',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF92400E),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Transfer ${animal.name} & share medical records to a new farmer',
                            style: TextStyle(
                              color: isDark ? Brand.darkMuted : const Color(0xFFB45309),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Sell',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Section Title: Add Records & Manage Data
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Clinical & Farm Records',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isGoshala
                    ? 'Previous records: View Only'
                    : (isDoctor
                        ? 'Medical: Add, edit & delete'
                        : 'Tap card to add record'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 6 Quick Action Grid Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.82,
            children: [
              _gridCard(
                context,
                Icons.info_outline_rounded,
                'Basic Info',
                () => _showBasicInfo(context),
                badge: isGoshala ? 'View Only' : null,
              ),
              _gridCard(
                context,
                Icons.child_care_rounded,
                'Calving & Calves',
                (isDoctor || isGoshala)
                    ? () => _showViewOnlyCalvingHistory(context)
                    : _openAddCalvingModal,
                badge: animal.calvingCount > 0
                    ? '${animal.calvingCount} Calvings'
                    : ((isDoctor || isGoshala) ? 'View Only' : null),
              ),
              _gridCard(
                context,
                Icons.vaccines_outlined,
                'Vaccinations',
                isGoshala
                    ? () => _showViewOnlyActivityHistory(
                          context,
                          title: 'Vaccination Records',
                          subtitle: 'Previous vaccination history for ${animal.name}',
                          type: ActivityType.vaccine,
                          summaryLabel: 'Latest Vaccination',
                          summaryValue: animal.lastVaccine,
                          icon: Icons.vaccines_rounded,
                          accentColor: Brand.green,
                        )
                    : (isDoctor
                        ? () => _openVaccinationManagementSheet()
                        : _openAddVaccinationModal),
                badge: isGoshala
                    ? 'View Only'
                    : (animal.lastVaccine != 'None recorded' ? 'Logged' : 'Add (+)'),
              ),
              _gridCard(
                context,
                Icons.medication_outlined,
                'Deworming',
                isGoshala
                    ? () => _showViewOnlyActivityHistory(
                          context,
                          title: 'Deworming Records',
                          subtitle: 'Previous deworming history for ${animal.name}',
                          type: ActivityType.deworming,
                          summaryLabel: 'Latest Deworming',
                          summaryValue: animal.lastDeworming,
                          icon: Icons.medication_liquid_rounded,
                          accentColor: const Color(0xFF2563EB),
                        )
                    : (isDoctor
                        ? () => _openDewormingManagementSheet()
                        : _openAddDewormingModal),
                badge: isGoshala
                    ? 'View Only'
                    : (animal.lastDeworming != 'None recorded' ? 'Logged' : 'Add (+)'),
              ),
              _gridCard(
                context,
                Icons.water_drop_outlined,
                'Milk Records',
                (isDoctor || isGoshala)
                    ? () => _showViewOnlyMilkHistory(context)
                    : _openRecordMilkModal,
                badge: animal.dailyMilk > 0
                    ? '${animal.dailyMilk}L'
                    : ((isDoctor || isGoshala) ? 'View Only' : 'Add (+)'),
              ),
              isDoctor
                  ? _gridCard(context, Icons.medical_services_outlined, 'Vet Health Check', _openAddHealthModal, badge: animal.vetRecords.isNotEmpty ? '${animal.vetRecords.length} Vet Rx' : 'Add (+)')
                  : _gridCard(context, Icons.medical_services_outlined, 'Doctor Records', () => _showFarmerDoctorRecordsModal(context), badge: animal.vetRecords.isNotEmpty ? '${animal.vetRecords.length} Records' : 'View Only'),
            ],
          ),

          const SizedBox(height: 22),

          // Official Veterinary Health Records Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded, color: Brand.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Veterinary Doctor Records',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isDoctor)
                InkWell(
                  onTap: _openAddHealthModal,
                  child: const Text(
                    '+ Add Checkup',
                    style: TextStyle(
                      color: Brand.green,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Brand.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 12, color: Brand.green),
                      SizedBox(width: 4),
                      Text(
                        'Doctor Verified Only',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Brand.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (animal.vetRecords.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Brand.green.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.medical_services_outlined, color: Brand.green, size: 26),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No Veterinary Doctor Records Yet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isDoctor
                        ? 'Official clinical examinations, prescriptions, and diagnosis given by visiting veterinary doctors will be recorded here.'
                        : (isGoshala
                            ? 'Official clinical examinations and prescriptions given by visiting veterinary doctors are view-only for Goshala caretakers.'
                            : 'Official clinical examinations and prescriptions given by visiting veterinary doctors will appear here. Farmers cannot self-record doctor prescriptions.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                  const SizedBox(height: 12),
                  if (isDoctor)
                    ElevatedButton.icon(
                      onPressed: _openAddHealthModal,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add Doctor Checkup Record'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VetConsultScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.call_rounded, size: 16, color: Brand.green),
                      label: const Text('Request Vet Consultation / Visit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : Brand.forest,
                        side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                ],
              ),
            )
          else
            ...animal.vetRecords.map((vr) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Brand.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.verified_user_rounded, color: Brand.green, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vr.doctorName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                              if (vr.doctorRegNo != null && vr.doctorRegNo!.isNotEmpty)
                                Text(
                                  'VCI / State Reg: ${vr.doctorRegNo}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? Brand.darkMuted : Brand.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? Brand.darkPale : Brand.pale,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            vr.date,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Brand.green),
                          ),
                        ),
                        if (isDoctor) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            icon: const Icon(Icons.edit_note_rounded, size: 22, color: Brand.green),
                            tooltip: 'Edit Prescription / Diagnosis',
                            onPressed: () => _openEditHealthModal(vr),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFEF4444)),
                            tooltip: 'Delete Clinical Record',
                            onPressed: () => _confirmDeleteHealthRecord(vr.id),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: isDark ? Brand.darkBorder : Brand.border),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diagnosis: ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Expanded(
                          child: Text(vr.diagnosis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFE11D48))),
                        ),
                      ],
                    ),
                    if (vr.symptoms.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Symptoms: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              vr.symptoms,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rx / Treatment: ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            vr.treatment,
                            style: const TextStyle(fontSize: 12.5, color: Brand.green, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    if (vr.clinicOrHospital != null && vr.clinicOrHospital!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Dispensary: ${vr.clinicOrHospital}',
                        style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                    if (vr.followUpDate != null && vr.followUpDate!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkSurface : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: isDark ? const Color(0xFFD97706).withValues(alpha: 0.3) : Colors.amber.shade200),
                        ),
                        child: Text(
                          'Next Follow-up Due: ${vr.followUpDate}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? const Color(0xFFFBBF24) : Colors.amber.shade900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),

          // Recent Activity Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Recent Animal Activity',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HealthTimelineScreen(animal: activeAnimal)),
                ),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (animal.activities.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Brand.cream,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Text(
                isGoshala
                    ? 'No previous activity logged yet. Tap "Update Health Record" above to log a shelter health update.'
                    : 'No activity logged yet. Tap any card above to log vaccinations, deworming, or veterinary checkups.',
                style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
              ),
            )
          else
            ...animal.activities.take(6).map((act) {
              final iconAndColor = switch (act.type) {
                ActivityType.vaccine => (Icons.vaccines_rounded, Brand.green),
                ActivityType.deworming => (Icons.medication_liquid_rounded, const Color(0xFF2563EB)),
                ActivityType.milk => (Icons.water_drop_rounded, const Color(0xFF0D9488)),
                ActivityType.calving => (Icons.child_care_rounded, const Color(0xFFD97706)),
                ActivityType.health => (Icons.healing_rounded, const Color(0xFFE11D48)),
                ActivityType.ai => (Icons.auto_awesome_rounded, const Color(0xFF7C3AED)),
                ActivityType.vetRecord => (Icons.medical_services_rounded, const Color(0xFF8A6BB7)),
              };

              final isMedical = act.type == ActivityType.vaccine || act.type == ActivityType.deworming;
              final actIndex = animal.activities.indexOf(act);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _activityCard(
                  icon: iconAndColor.$1,
                  title: act.title,
                  date: act.date,
                  status: act.status,
                  color: iconAndColor.$2,
                  onEdit: (isDoctor && isMedical)
                      ? () {
                          if (act.type == ActivityType.vaccine) {
                            _openEditVaccinationModal(actIndex, act);
                          } else {
                            _openEditDewormingModal(actIndex, act);
                          }
                        }
                      : null,
                  onDelete: (isDoctor && isMedical)
                      ? () => _confirmDeleteActivity(
                            actIndex,
                            act.title,
                            act.type == ActivityType.vaccine ? 'Vaccination' : 'Deworming',
                          )
                      : null,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _gridCard(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    String? badge,
  }) {
    final isDark = Brand.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          boxShadow: [
            BoxShadow(
              color: Brand.forest.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark ? Brand.darkPale : Brand.pale,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 22),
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
            if (badge != null) ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF86EFAC).withValues(alpha: 0.15) : Brand.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    badge,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _activityCard({
    required IconData icon,
    required String title,
    required String date,
    required String status,
    required Color color,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: isDark ? Colors.white : Brand.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          if (onEdit != null || onDelete != null) ...[
            const SizedBox(width: 4),
            if (onEdit != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(Icons.edit_note_rounded, size: 20, color: Brand.green),
                tooltip: 'Edit Medical Record',
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFEF4444)),
                tooltip: 'Delete Medical Record',
                onPressed: onDelete,
              ),
          ],
        ],
      ),
    );
  }

  void _showQrDialog(BuildContext context) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Brand.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.qr_code_2_rounded, color: Brand.green, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "${animal.name}'s Digital ID",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 170,
              height: 170,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.green.withValues(alpha: 0.25),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Brand.green.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.qr_code_2_rounded,
                size: 130,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: animal.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied ID ${animal.id} to clipboard!'),
                    backgroundColor: Brand.forest,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'PashuArogya ID: ${animal.id}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                  ],
                ),
              ),
            ),
            if (animal.tagNumber != null) ...[
              const SizedBox(height: 8),
              Text(
                'Bharat Pashudhan Tag: ${animal.tagNumber}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Brand.green,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              'Passport Code: ${animal.healthPassportCode}',
              style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.forest,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showBasicInfo(BuildContext context) {
    final animal = activeAnimal;
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${animal.name} - Basic Information', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDoctor || isGoshala) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkPale : Brand.pale,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? const Color(0xFF166534) : Brand.green.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, size: 16, color: Brand.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isGoshala
                              ? 'Goshala Sanctuary Policy • Personal details are View-Only'
                              : 'Owner Managed Details • Read-Only for Veterinary Doctor',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              _infoRow(AppLanguage.tr(en: 'Name', mr: 'नाव'), animal.name),
              _infoRow(AppLanguage.tr(en: 'Species', mr: 'प्रकार'), animal.species),
              _infoRow(AppLanguage.tr(en: 'Breed', mr: 'जात'), animal.breed),
              _infoRow(AppLanguage.tr(en: 'Age', mr: 'वय'), animal.age),
              _infoRow(AppLanguage.tr(en: 'Gender', mr: 'लिंग'), animal.gender),
              _infoRow(AppLanguage.tr(en: 'Ear Tag', mr: 'टॅग'), animal.tagNumber ?? 'Not tagged'),
              _infoRow('PashuArogya ID', animal.id),
              _infoRow(AppLanguage.tr(en: 'Calvings', mr: 'वेतांची संख्या'), '${animal.calvingCount} Calvings'),
              _infoRow(AppLanguage.tr(en: 'Calves / Children', mr: 'वासरू माहिती'), animal.calvesRecords),
              _infoRow('Lactation Stage', animal.lactationStage),
              _infoRow('Daily Milk Yield', animal.dailyMilk > 0 ? '${animal.dailyMilk} L/day' : 'Recorded in Herd registry'),
              _infoRow('Health Status', animal.status),
              if (animal.notes.isNotEmpty) _infoRow('Special Notes', animal.notes),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          if (!isDoctor && !isGoshala)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _openEditModal();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Brand.green, foregroundColor: Colors.white),
              child: const Text('Edit Details'),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    final isDark = Brand.isDark(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w700)),
          Text(value, style: TextStyle(fontSize: 13.5, color: isDark ? Colors.white : Brand.forest, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  void _openServerTransferRequestModal() {
    if (isDoctor || isGoshala) return;
    final animal = activeAnimal;
    final mobileController = TextEditingController();
    final reasonController = TextEditingController();
    var isSubmitting = false;
    String? errorMessage;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (modalContext) {
        final isDark = Brand.isDark(modalContext);
        return StatefulBuilder(
          builder: (modalContext, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(modalContext).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Request animal ownership transfer',
                  style: TextStyle(
                    color: isDark ? Colors.white : Brand.forest,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${animal.name} will remain in your herd until the recipient accepts and you finalize the transfer.',
                  style: TextStyle(
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Recipient farmer mobile number',
                    hintText: 'Enter the number registered to their account',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Transfer note (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final mobile = mobileController.text.trim();
                          if (mobile.replaceAll(RegExp(r'\D'), '').length < 8) {
                            setModalState(() {
                              errorMessage = 'Enter a valid recipient mobile number.';
                            });
                            return;
                          }
                          setModalState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });
                          try {
                            final transfer = await controller.requestTransfer(
                              animal: animal,
                              targetMobile: mobile,
                              reason: reasonController.text.trim(),
                            );
                            if (!modalContext.mounted) return;
                            Navigator.pop(modalContext);
                            await controller.refreshFromBackend();
                            if (!mounted) return;
                            final reference =
                                transfer['transfer_reference']?.toString() ??
                                transfer['id']?.toString() ??
                                'created';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Transfer request $reference sent. The recipient must accept before ownership can change.',
                                ),
                                duration: const Duration(seconds: 5),
                              ),
                            );
                          } on BackendApiException catch (error) {
                            if (modalContext.mounted) {
                              setModalState(() {
                                isSubmitting = false;
                                errorMessage = error.message;
                              });
                            }
                          } on Object {
                            if (modalContext.mounted) {
                              setModalState(() {
                                isSubmitting = false;
                                errorMessage =
                                    'The transfer request could not be completed. Please try again.';
                              });
                            }
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send transfer request'),
                ),
              ],
            ),
          ),
        ),
      );
      },
    ).whenComplete(() {
      mobileController.dispose();
      reasonController.dispose();
    });
  }

  // --- Legacy transfer UI retained below only until its dependent certificate
  // widgets are migrated; visible actions use the server-backed flow above. ---
  // ignore: unused_element
  void _openSellAndTransferModal() {
    if (isDoctor || isGoshala) return;
    final animal = activeAnimal;
    final registry = FarmerRegistryService();
    final buyerIdCtrl = TextEditingController(text: 'FAR-MH-4420');
    final priceCtrl = TextEditingController(text: '45000');
    final notesCtrl = TextEditingController(
      text: 'Healthy milch cow with verified Digital Health Passport and complete veterinary history.',
    );

    BuyerFarmer? selectedBuyer = registry.findFarmerById(buyerIdCtrl.text.trim());
    String? searchError;
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (modalCtx) => StatefulBuilder(
        builder: (modalCtx, setMState) {
          final isDark = Brand.isDark(modalCtx);
          void doSearch() {
            final query = buyerIdCtrl.text.trim();
            if (query.isEmpty) {
              setMState(() {
                searchError = 'Please enter a Farmer Unique ID or mobile number';
                selectedBuyer = null;
              });
              return;
            }
            final result = registry.findFarmerById(query);
            setMState(() {
              if (result != null) {
                selectedBuyer = result;
                searchError = null;
              } else {
                selectedBuyer = null;
                searchError = 'No farmer found with ID "$query" in PashuArogya network.';
              }
            });
          }

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(modalCtx).size.height * 0.92,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkBorder : Brand.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.handshake_rounded, color: Color(0xFFD97706), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sell Animal & Transfer Data',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isDark ? Colors.white : Brand.forest,
                              ),
                            ),
                            Text(
                              'Transfer ${animal.name} & share medical records',
                              style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(modalCtx),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Animal Being Sold Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Brand.cream,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            animal.photoUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 50,
                              height: 50,
                              color: isDark ? Brand.darkPale : Brand.pale,
                              child: Icon(Icons.pets, color: isDark ? Colors.white : Brand.forest),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${animal.name} (${animal.species} • ${animal.breed})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tag: ${animal.tagNumber ?? animal.id} • ${animal.age} • ${animal.dailyMilk} L/day',
                                style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '✓ ${animal.activities.length} activities & ${animal.vetRecords.length} vet health records included',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Step 1: Search Buyer Farmer ID
                  Text(
                    AppLanguage.tr(en: 'Step 1: Enter Buyer Farmer Unique ID', mr: 'पायरी १: खरेदीदार शेतकरी ID टाका'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: buyerIdCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'e.g. FAR-MH-4420 or Mobile No',
                            prefixIcon: const Icon(Icons.person_search_rounded, color: Brand.green),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onSubmitted: (_) => doSearch(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: doSearch,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.forest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Search', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Quick Suggestion Chips for Registered Farmers
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Text('Quick Select: ', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted, fontWeight: FontWeight.w600)),
                      ...registry.farmers.take(3).map((f) => ActionChip(
                        label: Text('${f.id} (${f.name.split(' ').first})'),
                        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        backgroundColor: selectedBuyer?.id == f.id
                            ? (isDark ? Brand.darkPale : Brand.pale)
                            : (isDark ? Brand.darkCard : Colors.white),
                        side: BorderSide(
                          color: selectedBuyer?.id == f.id
                              ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                              : (isDark ? Brand.darkBorder : Brand.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                        onPressed: () {
                          buyerIdCtrl.text = f.id;
                          doSearch();
                        },
                      )),
                    ],
                  ),

                  if (searchError != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF450A0A) : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? const Color(0xFFDC2626) : Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline_rounded, color: isDark ? const Color(0xFFFCA5A5) : Colors.red.shade700, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              searchError!,
                              style: TextStyle(
                                color: isDark ? const Color(0xFFFECACA) : Colors.red.shade900,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Buyer Card if Found
                  if (selectedBuyer != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Brand.darkBorder : Brand.green, width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Brand.forest.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                                child: Icon(Icons.person_rounded, color: isDark ? Colors.white : Brand.forest),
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
                                            selectedBuyer!.name,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 15,
                                              color: isDark ? Colors.white : Brand.forest,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(Icons.verified_rounded, color: Brand.green, size: 16),
                                      ],
                                    ),
                                    Text(
                                      'ID: ${selectedBuyer!.id} • ${selectedBuyer!.village}, ${selectedBuyer!.district}',
                                      style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Divider(height: 20, color: isDark ? Brand.darkBorder : Brand.border),
                          // Cattle Count & Capacity
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  Text('Current Cattle', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selectedBuyer!.cowCount} Animals',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                ],
                              ),
                              Container(height: 24, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                              Column(
                                children: [
                                  Text('Farm Capacity', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selectedBuyer!.cowCount} / ${selectedBuyer!.farmCapacity} Slots',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                    ),
                                  ),
                                ],
                              ),
                              Container(height: 24, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                              Column(
                                children: [
                                  Text('Available Slots', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selectedBuyer!.availableSlots} Slots Free',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: selectedBuyer!.availableSlots > 0
                                          ? (isDark ? Colors.white : Brand.forest)
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Visit Profile Button
                          OutlinedButton.icon(
                            onPressed: () => _openBuyerFarmProfile(modalCtx, selectedBuyer!),
                            icon: const Icon(Icons.remove_red_eye_rounded, size: 16),
                            label: Text(AppLanguage.tr(
                              en: 'Visit ${selectedBuyer!.name}’s Farm Profile & Livestock',
                              mr: '${selectedBuyer!.name} यांचा गोठा व जनावरे पहा',
                            )),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark ? Colors.white : Brand.forest,
                              side: BorderSide(color: isDark ? Brand.darkBorder : Brand.green),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size.fromHeight(38),
                              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Step 2: Agreed Price and Terms
                  Text(
                    AppLanguage.tr(en: 'Step 2: Sale & Handoff Agreement', mr: 'पायरी २: विक्री व हस्तांतरण करार'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppLanguage.tr(en: 'Agreed Selling Price (₹)', mr: 'विक्री किंमत (₹)'),
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Transfer Memo / Health Notes',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Herd Deduction & Addition Impact Indicator
                  if (selectedBuyer != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFFD97706).withValues(alpha: 0.4) : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.sync_alt_rounded, color: Color(0xFFD97706), size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Data & Inventory Synchronization Impact',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                  color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '• Your Farm Herd: ${controller.animals.length} animals ➔ ${controller.animals.length - 1} animals (deducted by 1)\n'
                            "• ${selectedBuyer!.name}'s Herd: ${selectedBuyer!.cowCount} animals ➔ ${selectedBuyer!.cowCount + 1} animals (increased by 1)\n"
                            '• Digital Health Passport #${animal.healthPassportCode} and all medical history entries will be transferred permanently.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF78350F),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 18),

                  // Confirm Transfer Button
                  ElevatedButton(
                    onPressed: selectedBuyer == null || isProcessing
                        ? null
                        : () async {
                            setMState(() => isProcessing = true);
                            await Future.delayed(const Duration(milliseconds: 500));

                            final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                            final notes = notesCtrl.text.trim();

                            try {
                              final record = controller.sellAndTransferAnimal(
                                animalId: animal.id,
                                toFarmerId: selectedBuyer!.id,
                                fromFarmerName: 'Current Farm Owner',
                                salePrice: price,
                                notes: notes,
                              );

                              if (modalCtx.mounted) {
                                Navigator.pop(modalCtx);
                              }
                              if (mounted) {
                                _showTransferSuccessDialog(record, selectedBuyer!);
                              }
                            } catch (e) {
                              setMState(() => isProcessing = false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Text(
                            AppLanguage.tr(en: 'Confirm Sale & Transfer Records', mr: 'हस्तांतरण निश्चित करा'),
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Modal: Visit Buyer Farm Profile & Existing Livestock ---
  void _openBuyerFarmProfile(BuildContext parentCtx, BuyerFarmer buyer) {
    showModalBottomSheet(
      context: parentCtx,
      isScrollControlled: true,
      backgroundColor: Brand.surfaceOf(parentCtx),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.90,
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : Brand.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: isDark ? Brand.darkPale : Brand.pale,
                    child: Icon(Icons.agriculture_rounded, color: isDark ? Colors.white : Brand.forest, size: 28),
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
                                buyer.farmName,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_rounded, color: Brand.green, size: 16),
                          ],
                        ),
                        Text(
                          'Owner: ${buyer.name} • ID: ${buyer.id}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${buyer.village}, Tal. ${buyer.district}, ${buyer.state}',
                          style: TextStyle(fontSize: 11.5, color: isDark ? Brand.darkMuted : Brand.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              Divider(height: 24, color: isDark ? Brand.darkBorder : Brand.border),
              // Herd Summary Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text('Total Cattle', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                        const SizedBox(height: 2),
                        Text(
                          '${buyer.cowCount} Animals',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                    Container(height: 28, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                    Column(
                      children: [
                        Text('Farm Capacity', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                        const SizedBox(height: 2),
                        Text(
                          '${buyer.farmCapacity} Slots',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                          ),
                        ),
                      ],
                    ),
                    Container(height: 28, width: 1, color: isDark ? Brand.darkBorder : Brand.border),
                    Column(
                      children: [
                        Text('Available Space', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted)),
                        const SizedBox(height: 2),
                        Text(
                          '${buyer.availableSlots} Slots Free',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLanguage.tr(
                  en: 'Cows & Livestock currently at this Farm:',
                  mr: 'या गोठ्यातील सध्याची जनावरे:',
                ),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 8),
              // Animals List
              Expanded(
                child: ListView.separated(
                  itemCount: buyer.animals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final a = buyer.animals[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? Brand.darkPale : Brand.pale,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.pets, color: isDark ? Colors.white : Brand.forest, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${a.name} (${a.breed})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                                Text(
                                  '${a.species} • ${a.age} • Tag: ${a.tagNumber ?? a.id}',
                                  style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                                ),
                                if (a.dailyMilk > 0)
                                  Text(
                                    'Milk Yield: ${a.dailyMilk} L/day',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Brand.green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              a.status,
                              style: TextStyle(
                                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Brand.forest,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  AppLanguage.tr(en: '← Return to Transfer', mr: '← परत जा'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Dialog: Transfer Certificate & Success Confirmation ---
  void _showTransferSuccessDialog(OwnershipTransferRecord record, BuyerFarmer buyer) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Brand.isDark(ctx);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: Brand.green, size: 48),
              ),
              const SizedBox(height: 16),
              Text(
                'Animal Transferred Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Digital Transfer Ref: ${record.transferId}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Brand.darkMuted : Brand.muted),
              ),
              Divider(height: 24, color: isDark ? Brand.darkBorder : Brand.border),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.cream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow('Animal Transferred', record.animalName),
                    _infoRow('New Owner Farmer', '${buyer.name} (${buyer.id})'),
                    _infoRow('Sale Amount', '₹${record.salePrice.toStringAsFixed(0)}'),
                    _infoRow('Digital Passport Transferred', record.healthPassportCode),
                    _infoRow('Date of Transfer', record.date),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? const Color(0xFFD97706).withValues(alpha: 0.4) : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${record.animalName} has been deducted from your farm. ${buyer.name}'s herd count is now ${buyer.cowCount} animals.",
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close AnimalProfileScreen back to AnimalsScreen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${record.animalName} transferred to ${buyer.name} successfully.'),
                  backgroundColor: Brand.forest,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Done & Return to My Animals', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      );
    },
  );
}
}

/// Self-contained modal sheet allowing Goshala owners to update ONLY the
/// animal's shelter health record (status + health care observation), keeping
/// personal details and previous medical history strictly read-only.
class _GoshalaUpdateHealthRecordSheet extends StatefulWidget {
  const _GoshalaUpdateHealthRecordSheet({
    required this.animal,
    required this.isDark,
  });

  final Animal animal;
  final bool isDark;

  @override
  State<_GoshalaUpdateHealthRecordSheet> createState() =>
      _GoshalaUpdateHealthRecordSheetState();
}

class _GoshalaUpdateHealthRecordSheetState
    extends State<_GoshalaUpdateHealthRecordSheet> {
  static const List<String> _statuses = [
    'Healthy',
    'Under Treatment',
    'Recovery',
    'Adoption Ready',
  ];

  late String _selectedStatus;
  final _observationCtrl = TextEditingController();
  late final TextEditingController _dateCtrl;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final raw = widget.animal.status.toLowerCase();
    if (raw.contains('adoption')) {
      _selectedStatus = 'Adoption Ready';
    } else if (raw.contains('recover')) {
      _selectedStatus = 'Recovery';
    } else if (raw.contains('treatment') ||
        raw.contains('attention') ||
        raw.contains('sick')) {
      _selectedStatus = 'Under Treatment';
    } else {
      _selectedStatus = 'Healthy';
    }
    final now = DateTime.now();
    _dateCtrl = TextEditingController(
      text: '${now.day}/${now.month}/${now.year}',
    );
  }

  @override
  void dispose() {
    _observationCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final obs = _observationCtrl.text.trim();
    if (obs.isEmpty) {
      setState(() {
        _validationError =
            'Please enter a health observation or care update note.';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.pop(context, <String, String>{
      'status': _selectedStatus,
      'observation': obs,
      'date': _dateCtrl.text.trim().isNotEmpty ? _dateCtrl.text.trim() : 'Today',
    });
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    final muted = widget.isDark ? Brand.darkMuted : Brand.muted;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    color: Brand.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Update Health Record',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        Text(
                          '${widget.animal.name} • Shelter health status & care log',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_rounded, color: titleColor),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Current Health Status'),
                items: _statuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _selectedStatus = v ?? 'Healthy'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'DD/MM/YYYY',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _observationCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Health Observation / Care Update *',
                  hintText:
                      'e.g. Appetite normal, wound dressing completed, temperature 101.2°F',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _validationError!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text(
                    'Save Health Record',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
}
