import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Widgets/pashu_app_states.dart';
import 'animal_profile_screen.dart';
import 'animal_transfer_requests_screen.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({this.onBack, super.key});
  final VoidCallback? onBack;

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  final controller = AnimalsController();

  @override
  void initState() {
    super.initState();
    controller.addListener(_onControllerUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.refreshFromBackend();
      }
    });
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerUpdate);
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  // Pre-defined breeds per species for Indian dairy & livestock farming
  static const Map<String, List<String>> _breedsBySpecies = {
    'Cow': [
      'Gir Cow (गीर)',
      'Sahiwal (साहिवाल)',
      'Red Sindhi (लाल सिंधी)',
      'Khillari (खिल्लार)',
      'Dangi (डांगी)',
      'Deoni (देवणी)',
      'Tharparkar (थारपारकर)',
      'Holstein Friesian / HF Cross (एचएफ संकरित)',
      'Jersey Cross (जर्सी)',
      'Desi Non-Descript (गावरान / देशी)',
      'Other / Custom Breed',
    ],
    'Buffalo': [
      'Murrah Buffalo (मुर्राह)',
      'Jaffarabadi (जाफराबादी)',
      'Mehsana (मेहसाणा)',
      'Surti (सुरती)',
      'Pandharpuri (पंढरपुरी)',
      'Nagpuri (नागपुरी)',
      'Nili Ravi (नीली रावी)',
      'Desi Buffalo (गावरान म्हैस)',
      'Other / Custom Breed',
    ],
    'Goat': [
      'Osmanabadi (उस्मानाबादी)',
      'Boer (बोअर)',
      'Sirohi (सिरोही)',
      'Barbari (बरबरी)',
      'Jamnapari (जमनापारी)',
      'Beetal (बीटल)',
      'Sangamneri (संगमनेरी)',
      'Berari (बेरारी)',
      'Desi Goat (देशी शेळी)',
      'Other / Custom Breed',
    ],
    'Sheep': [
      'Deccani (दख्खनी)',
      'Marwari (मारवाडी)',
      'Nellore (नेल्लोर)',
      'Madgyal (माडग्याळ)',
      'Bellary (बेल्लारी)',
      'Rambouillet Cross (रॅम्ब्युलेट)',
      'Other / Custom Breed',
    ],
  };

  Future<void> _openAnimalModal({Animal? animalToEdit}) async {
    final isEditing = animalToEdit != null;
    final isDark = Brand.isDark(context);

    final nameController = TextEditingController(text: animalToEdit?.name ?? '');
    final ageYearsController = TextEditingController(
      text: animalToEdit != null ? animalToEdit.age.replaceAll(RegExp(r'[^0-9]'), '') : '3',
    );
    final tagController = TextEditingController(text: animalToEdit?.tagNumber ?? '');
    final calvesRecordsController = TextEditingController(
      text: animalToEdit?.calvesRecords ?? '',
    );
    final milkController = TextEditingController(
      text: animalToEdit != null && animalToEdit.dailyMilk > 0
          ? animalToEdit.dailyMilk.toStringAsFixed(1)
          : '8.0',
    );
    final customBreedController = TextEditingController();
    final notesController = TextEditingController(text: animalToEdit?.notes ?? '');

    String selectedSpecies = animalToEdit?.species ?? 'Cow';
    String selectedGender = animalToEdit?.gender ?? 'Female';
    String selectedBreed = animalToEdit?.breed != null
        ? (AppLanguage.isEnglish ? AppLanguage.clean(animalToEdit!.breed) : animalToEdit!.breed)
        : (AppLanguage.isEnglish ? 'Gir Cow' : 'Gir Cow (गीर)');
    int calvingCount = animalToEdit?.calvingCount ?? (selectedGender == 'Female' ? 1 : 0);
    String lactationStage = animalToEdit?.lactationStage != null
        ? ['Milking', 'Dry', 'Pregnant', 'Heifer'].firstWhere(
            (s) => animalToEdit!.lactationStage.toLowerCase().startsWith(s.toLowerCase()),
            orElse: () => 'Milking',
          )
        : 'Milking';
    String status = animalToEdit?.status ?? 'Healthy';
    XFile? capturedPhoto;
    final picker = ImagePicker();
    var isSaving = false;

    // Ensure selected breed is valid for species
    final breedList = _breedsBySpecies[selectedSpecies] ?? _breedsBySpecies['Cow']!;
    final effectiveBreedList = AppLanguage.isEnglish
        ? breedList.map((b) => AppLanguage.clean(b)).toList()
        : breedList;
    if (!effectiveBreedList.contains(selectedBreed) && selectedBreed != 'Other / Custom Breed') {
      selectedBreed = effectiveBreedList.first;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final rawBreeds = _breedsBySpecies[selectedSpecies] ?? _breedsBySpecies['Cow']!;
          final currentBreeds = AppLanguage.isEnglish
              ? rawBreeds.map((b) => AppLanguage.clean(b)).toList()
              : rawBreeds;
          if (!currentBreeds.contains(selectedBreed) && selectedBreed != 'Other / Custom Breed') {
            selectedBreed = currentBreeds.first;
          }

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
                          isEditing ? 'Update Animal Details' : 'Add Livestock to Farm',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: isDark ? Brand.darkMuted : Brand.muted),
                        onPressed: () => Navigator.pop(ctx, false),
                      ),
                    ],
                  ),
                  Text(
                    isEditing
                        ? 'Update the animal profile stored by PashuArogya'
                        : 'Register an animal with a PashuArogya Digital Health Passport',
                    style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Only name, species, breed, age, gender and ear-tag ID are synced. '
                    'Photo, clinical status, milk, calving and notes are not saved to the service yet.',
                    style: TextStyle(fontSize: 11, color: Colors.deepOrange),
                  ),
                  const SizedBox(height: 18),

                  // 1. Species Choice
                  Text(
                    AppLanguage.tr(en: 'Animal Type / Species', mr: 'प्राण्याचा प्रकार'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Cow', 'Buffalo', 'Goat', 'Sheep'].map((s) {
                      final isSel = selectedSpecies == s;
                      final labelText = AppLanguage.isEnglish
                          ? s
                          : switch (s) {
                              'Cow' => 'गाय (Cow)',
                              'Buffalo' => 'म्हैस (Buffalo)',
                              'Goat' => 'शेळी (Goat)',
                              'Sheep' => 'मेंढी (Sheep)',
                              _ => s,
                            };
                      return ChoiceChip(
                        label: Text(labelText),
                        selected: isSel,
                        selectedColor: isDark ? Brand.darkPale : Brand.pale,
                        backgroundColor: isDark ? Brand.darkCard : Brand.cream,
                        labelStyle: TextStyle(
                          color: isSel
                              ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                              : (isDark ? Brand.darkText : Brand.ink),
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                        side: BorderSide(
                          color: isSel
                              ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                              : (isDark ? Brand.darkBorder : Brand.border),
                          width: isSel ? 1.5 : 1.0,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setModalState(() {
                              selectedSpecies = s;
                              selectedBreed = (_breedsBySpecies[s] ?? []).first;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 2. Photo Upload Box
                  InkWell(
                    onTap: () async {
                      final img = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 80,
                      );
                      if (img != null) {
                        setModalState(() => capturedPhoto = img);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkCard : Brand.cream,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              capturedPhoto != null
                                  ? Icons.check_circle_rounded
                                  : Icons.add_a_photo_outlined,
                              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                              size: 28,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              capturedPhoto != null
                                  ? 'Photo Attached (${capturedPhoto!.name})'
                                  : '+ Take or Upload Animal Photo',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : Brand.forest,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Animal Name
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: AppLanguage.tr(en: 'Animal Name *', mr: 'जनावराचे नाव *'),
                      hintText: 'e.g. Gauri, Kapila, Radha, Ganga',
                      prefixIcon: const Icon(Icons.pets_outlined, color: Brand.green),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Breed Dropdown (dynamic based on species)
                  Text(
                    AppLanguage.tr(en: 'Breed *', mr: 'जात *'),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: currentBreeds.contains(selectedBreed) ? selectedBreed : currentBreeds.first,
                    isExpanded: true,
                    dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.category_outlined, color: Brand.green),
                    ),
                    items: currentBreeds.map((b) {
                      return DropdownMenuItem(
                        value: b,
                        child: Text(b, style: TextStyle(fontSize: 13.5, color: isDark ? Brand.darkText : Brand.ink)),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedBreed = v);
                    },
                  ),
                  if (selectedBreed == 'Other / Custom Breed') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: customBreedController,
                      decoration: const InputDecoration(
                        labelText: 'Enter Custom Breed Name',
                        hintText: 'e.g. Jersey Cross HF',
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // 5. Age & Gender Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ageYearsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: AppLanguage.tr(en: 'Age in Years *', mr: 'वय (वर्षे) *'),
                            hintText: 'e.g. 3',
                            prefixIcon: const Icon(Icons.calendar_today_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedGender,
                          dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                          decoration: InputDecoration(
                            labelText: AppLanguage.tr(en: 'Gender', mr: 'लिंग'),
                          ),
                          items: ['Female', 'Male']
                              .map((g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(
                                      AppLanguage.isEnglish
                                          ? g
                                          : (g == 'Female' ? 'मादी (Female)' : 'नर (Male)'),
                                      style: TextStyle(fontSize: 13, color: isDark ? Brand.darkText : Brand.ink),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setModalState(() {
                                selectedGender = v;
                                if (v == 'Male') {
                                  calvingCount = 0;
                                  milkController.text = '0.0';
                                  lactationStage = 'N/A';
                                }
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 6. Ear Tag / 12-Digit Bharat Pashudhan RFID
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: tagController,
                          decoration: const InputDecoration(
                            labelText: 'Ear Tag / Bharat Pashudhan ID',
                            hintText: 'e.g. MH-12-84920 or 12 digits',
                            prefixIcon: Icon(Icons.qr_code_outlined, color: Brand.green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Generate INAPH Tag',
                        style: IconButton.styleFrom(
                          backgroundColor: isDark ? Brand.darkCard : Brand.pale,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final autoTag = 'MH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7, 12)}';
                          tagController.text = autoTag;
                          setModalState(() {});
                        },
                        icon: Icon(Icons.auto_fix_high_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 7. Calving Count & Parity (वेतांची संख्या - how many times gave birth)
                  if (selectedGender == 'Female') ...[
                    Container(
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
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLanguage.tr(en: 'Calving Count', mr: 'वेतांची संख्या'),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                        color: isDark ? Colors.white : Brand.forest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'How many times has she given birth to a new calf?',
                                      style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                                    ),
                                  ],
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton.filled(
                                      onPressed: calvingCount > 0
                                          ? () => setModalState(() => calvingCount--)
                                          : null,
                                      icon: const Icon(Icons.remove, size: 16),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Brand.green,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(32, 32),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: Text(
                                        '$calvingCount',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: isDark ? Colors.white : Brand.forest,
                                        ),
                                      ),
                                    ),
                                    IconButton.filled(
                                      onPressed: () => setModalState(() => calvingCount++),
                                      icon: const Icon(Icons.add, size: 16),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Brand.green,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(32, 32),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLanguage.isEnglish
                                ? (calvingCount == 0
                                    ? '• Status: Heifer - Has not calved yet'
                                    : (calvingCount == 1
                                        ? '• Status: First Calver'
                                        : '• Status: Multi-Calver ($calvingCount calvings)'))
                                : (calvingCount == 0
                                    ? '• Status: Heifer / Kalwad (कालवड) - Has not calved yet'
                                    : (calvingCount == 1
                                        ? '• Status: First Calver (पहिले वेत)'
                                        : '• Status: Multi-Calver ($calvingCount वेत)')),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: calvingCount > 0
                                  ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                  : (isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Children / Calves Records
                          Text(
                            AppLanguage.tr(
                              en: 'Calves & Offspring Records',
                              mr: 'Calves & Children Records (वासरू माहिती व नोंदी)',
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: calvesRecordsController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: calvingCount > 0
                                  ? 'e.g. 1 female calf (1.5 yr, healthy), 1 male calf (4 mo)'
                                  : AppLanguage.tr(
                                      en: 'No calves born yet (Heifer)',
                                      mr: 'No calves born yet (Heifer / Kalwad)',
                                    ),
                              contentPadding: const EdgeInsets.all(12),
                              filled: true,
                              fillColor: isDark ? Brand.darkSurface : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              ActionChip(
                                backgroundColor: isDark ? Brand.darkSurface : null,
                                label: Text('+ 1 Female Calf', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkText : null)),
                                onPressed: () {
                                  final current = calvesRecordsController.text.trim();
                                  calvesRecordsController.text = current.isEmpty
                                      ? '1 female calf (Healthy)'
                                      : '$current, 1 female calf (Healthy)';
                                  setModalState(() {});
                                },
                              ),
                              ActionChip(
                                backgroundColor: isDark ? Brand.darkSurface : null,
                                label: Text('+ 1 Male Calf', style: TextStyle(fontSize: 11, color: isDark ? Brand.darkText : null)),
                                onPressed: () {
                                  final current = calvesRecordsController.text.trim();
                                  calvesRecordsController.text = current.isEmpty
                                      ? '1 male calf (Healthy)'
                                      : '$current, 1 male calf (Healthy)';
                                  setModalState(() {});
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Daily Milk Yield & Lactation Stage Row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: milkController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Milk (L/day)',
                              hintText: 'e.g. 10.5',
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
                            dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                            decoration: InputDecoration(
                              labelText: AppLanguage.tr(en: 'Lactation Stage', mr: 'दुग्ध अवस्था'),
                            ),
                            items: [
                              'Milking',
                              'Dry',
                              'Pregnant',
                              'Heifer',
                            ]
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
                                        style: TextStyle(fontSize: 13, color: isDark ? Brand.darkText : Brand.ink),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setModalState(() => lactationStage = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],

                  // 8. Health Status
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    dropdownColor: isDark ? Brand.darkSurface : Colors.white,
                    decoration: InputDecoration(
                      labelText: AppLanguage.tr(en: 'Health Status', mr: 'आरोग्य स्थिती'),
                      prefixIcon: const Icon(Icons.health_and_safety_outlined, color: Brand.green),
                    ),
                    items: ['Healthy', 'Needs Attention', 'Under Treatment']
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                AppLanguage.isEnglish
                                    ? s
                                    : switch (s) {
                                        'Healthy' => 'निरोगी (Healthy)',
                                        'Needs Attention' => 'काळजी आवश्यक (Needs Attention)',
                                        'Under Treatment' => 'उपचार सुरू (Under Treatment)',
                                        _ => s,
                                      },
                                style: TextStyle(
                                  fontSize: 13,
                                  color: s == 'Healthy'
                                      ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                      : const Color(0xFFF59E0B),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => status = v);
                    },
                  ),
                  const SizedBox(height: 14),

                  // 9. Notes
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'Special Notes / Identification Marks',
                      hintText: 'e.g. White patch on forehead, dehorned',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save / Update Button
                  ElevatedButton(
                    onPressed: isSaving ? null : () async {
                      final enteredName = nameController.text.trim();
                      if (enteredName.isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter the animal name'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final finalBreed = selectedBreed == 'Other / Custom Breed' &&
                              customBreedController.text.trim().isNotEmpty
                          ? customBreedController.text.trim()
                          : selectedBreed;

                      final ageStr = ageYearsController.text.trim().isEmpty
                          ? '2 years'
                          : '${ageYearsController.text.trim()} years';

                      final dailyMilkYield = double.tryParse(milkController.text.trim()) ?? 0.0;
                      final tagNumber = tagController.text.trim().isEmpty ? null : tagController.text.trim();
                      final calvesText = calvesRecordsController.text.trim().isEmpty
                          ? (calvingCount > 0 ? '$calvingCount calves recorded' : 'No calves recorded')
                          : calvesRecordsController.text.trim();

                      final animal = Animal(
                        id: animalToEdit?.id ??
                            'pending-${DateTime.now().microsecondsSinceEpoch}',
                        backendId: animalToEdit?.backendId,
                        name: enteredName,
                        species: selectedSpecies,
                        breed: finalBreed,
                        age: ageStr,
                        gender: selectedGender,
                        tagNumber: tagNumber,
                        status: status,
                        photoUrl: capturedPhoto?.path ??
                            animalToEdit?.photoUrl ??
                            'assets/images/dashboard_reference.png',
                        dailyMilk: dailyMilkYield,
                        calvingCount: calvingCount,
                        calvesRecords: calvesText,
                        lactationStage: lactationStage,
                        notes: notesController.text.trim(),
                      );

                      setModalState(() => isSaving = true);
                      try {
                      if (isEditing) {
                        await controller.updateOnBackend(animal);
                      } else {
                        await controller.createOnBackend(animal);
                      }
                      if (ctx.mounted) Navigator.pop(ctx, true);
                      } on BackendApiException catch (error) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(error.message),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      } on Object {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: const Text('The animal could not be saved. Please try again.'),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      } finally {
                        if (ctx.mounted) setModalState(() => isSaving = false);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Brand.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                      isEditing ? 'Update Animal Details' : 'Save Animal & Issue Digital Passport',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (mounted) {
      setState(() {});
    }
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Animal updated successfully!'
                : 'Animal registered with Digital Health Passport!',
          ),
          backgroundColor: Brand.forest,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _openEditFarmCapacityDialog() {
    final originalCap = controller.farmCapacity;
    final capController = TextEditingController(text: originalCap.toString());
    final isDark = Brand.isDark(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        title: Text(
          'Farm Livestock Capacity',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the total number of livestock present at your farm. If your animal count increases, you can update it here or add new animals.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Brand.darkText : Brand.ink,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: capController,
              keyboardType: TextInputType.number,
              autofocus: true,
              onChanged: (val) {
                final parsed = int.tryParse(val.trim());
                if (parsed != null && parsed > 0) {
                  controller.setFarmCapacity(parsed, persist: false);
                  if (mounted) setState(() {});
                }
              },
              decoration: const InputDecoration(
                labelText: 'Total Farm Livestock Count',
                hintText: 'e.g. 5, 8, 12',
                prefixIcon: Icon(Icons.warehouse_outlined, color: Brand.green),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.setFarmCapacity(originalCap, persist: false);
              if (mounted) setState(() {});
              Navigator.pop(ctx);
            },
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final newCap = int.tryParse(capController.text.trim());
              if (newCap != null && newCap > 0) {
                await controller.setFarmCapacity(newCap, persist: true);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Farm livestock count updated to $newCap animals.'),
                      backgroundColor: Brand.forest,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Brand.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Count'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
          tooltip: 'Back',
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        titleSpacing: 0,
        title: Text(
          'My Animals',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Animal transfer requests',
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AnimalTransferRequestsScreen(),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: SizedBox(
                height: 36,
                child: ElevatedButton.icon(
                  onPressed: () => _openAnimalModal(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Animal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'animals_register_fab',
        onPressed: () => _openAnimalModal(),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Register Animal',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        backgroundColor: isDark ? const Color(0xFF16834B) : Brand.forest,
        elevation: 4,
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final registeredCount = controller.animals.length;
          final farmCap = controller.farmCapacity <= 0 ? 5 : controller.farmCapacity;
          final progress = (registeredCount / farmCap).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
            children: [
          // Total Registered Animals & Farm Capacity Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Brand.pale,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.green.withValues(alpha: 0.15),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.pets_rounded,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Total Registered Animals',
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _openEditFarmCapacityDialog,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isDark ? Brand.darkSurface : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark ? Brand.darkBorder : Brand.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 12,
                                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Farm Count',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$registeredCount of $farmCap animals registered on your farm',
                            style: TextStyle(
                              color: isDark ? const Color(0xFFCBD5E1) : Brand.forest,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: isDark ? const Color(0xFF334155) : Colors.white,
                    valueColor: const AlwaysStoppedAnimation<Color>(Brand.green),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        registeredCount >= farmCap
                            ? 'Herd complete • Add more anytime'
                            : '${farmCap - registeredCount} more slots in your farm count',
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _openAnimalModal(),
                      child: Text(
                        '+ Add New',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          if (controller.loadError != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_off_outlined, color: Colors.red),
                title: const Text('Animal records are unavailable'),
                subtitle: Text(controller.loadError!),
                trailing: IconButton(
                  tooltip: 'Retry',
                  onPressed: controller.refreshFromBackend,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            )
          else if (controller.isLoading && controller.animals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (controller.animals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: PashuEmptyCard(
                title: 'No animals yet',
                subtitle: 'Add your first animal',
                buttonText: 'Add Animal',
                onAction: () => _openAnimalModal(),
              ),
            )
          else
            ...controller.animals.map((animal) {
              final isLocalPhoto = !animal.photoUrl.startsWith('assets/') && File(animal.photoUrl).existsSync();
              return Padding(
                key: ValueKey(animal.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AnimalProfileScreen(animal: animal),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkCard : Brand.cream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? Brand.darkBorder : Brand.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: isLocalPhoto
                              ? Image.file(
                                  File(animal.photoUrl),
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  animal.photoUrl.startsWith('assets/')
                                      ? animal.photoUrl
                                      : 'assets/images/dashboard_reference.png',
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      animal.name,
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
                                  InkWell(
                                    onTap: () => _openAnimalModal(animalToEdit: animal),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Brand.darkPale
                                            : Brand.green.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isDark
                                              ? Brand.darkBorder
                                              : Brand.green.withValues(alpha: 0.22),
                                          width: 1,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.edit_outlined,
                                        size: 13,
                                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${animal.species} • ${animal.breed}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Brand.darkMuted : Brand.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Wrap(
                                spacing: 4,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    animal.age,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark ? Brand.darkText : Brand.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (animal.calvingCount > 0) ...[
                                    Text('•', style: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted, fontSize: 10)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        AppLanguage.isEnglish
                                            ? '${animal.calvingCount} Calvings'
                                            : '${animal.calvingCount} वेत',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (animal.dailyMilk > 0) ...[
                                    Text('•', style: TextStyle(color: isDark ? Brand.darkMuted : Brand.muted, fontSize: 10)),
                                    Text(
                                      '${animal.dailyMilk.toStringAsFixed(1)} L/day',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (animal.tagNumber != null && animal.tagNumber!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.qr_code_rounded, size: 12, color: Brand.muted),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        'Tag: ${animal.tagNumber}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: Brand.muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: animal.isHealthy
                                      ? (isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12))
                                      : Brand.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  animal.status,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: animal.isHealthy
                                        ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                                        : (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Brand.muted,
                          size: 26,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            ],
          );
        },
      ),
    );
  }
}
