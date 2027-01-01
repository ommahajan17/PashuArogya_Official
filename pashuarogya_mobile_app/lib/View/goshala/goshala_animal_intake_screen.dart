import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../Model/animals/animal.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_animal_repository.dart';
import '../../Services/backend_api_client.dart';

/// 3-Stage Goshala Animal Intake flow matching the 3-step reference screens:
/// Stage 1: Intake Type (Rescue / Stray, Surrender, Transfer, Donated) + Add Photos (max 5)
/// Stage 2: Animal Details (Name Optional, Estimated Age + Unit, Species, Breed, Gender, Ear Tag, Weight Kg)
/// Stage 3: Initial Health Check (Body Condition: Good/Moderate/Poor, Visible Issues: Skin/Injury/Lameness, Notes)
class GoshalaAnimalIntakeScreen extends StatefulWidget {
  const GoshalaAnimalIntakeScreen({super.key});

  @override
  State<GoshalaAnimalIntakeScreen> createState() =>
      _GoshalaAnimalIntakeScreenState();
}

class _GoshalaAnimalIntakeScreenState extends State<GoshalaAnimalIntakeScreen> {
  static const List<String> _intakeTypes = [
    'Rescue / Stray',
    'Surrender',
    'Transfer',
    'Donated',
  ];

  static const List<String> _speciesOptions = [
    'Cow',
    'Buffalo',
    'Calf',
    'Bull',
    'Goat',
  ];

  static const Map<String, List<String>> _breedsBySpecies = {
    'Cow': ['Gir', 'Sahiwal', 'Khillari', 'HF Cross', 'Jersey Cross', 'Desi'],
    'Buffalo': ['Murrah', 'Jaffarabadi', 'Mehsana', 'Pandharpuri', 'Desi'],
    'Calf': ['Gir', 'Sahiwal', 'Murrah', 'Khillari', 'Desi'],
    'Bull': ['Khillari', 'Gir', 'Sahiwal', 'Desi'],
    'Goat': ['Osmanabadi', 'Sirohi', 'Jamunapari', 'Desi'],
  };

  static const List<String> _ageUnits = ['Years', 'Months'];
  static const List<String> _genders = ['Female', 'Male'];
  static const List<String> _bodyConditions = ['Good', 'Moderate', 'Poor'];
  static const List<String> _visibleIssueOptions = [
    'Skin',
    'Injury',
    'Lameness',
  ];

  final ScrollController _scrollController = ScrollController();

  // Stage index: 0 = Stage 1, 1 = Stage 2, 2 = Stage 3
  int _currentStage = 0;

  // Stage 1 state
  String _intakeType = 'Rescue / Stray';
  final List<String> _photoPaths = [];

  // Stage 2 state
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _tagCtrl = TextEditingController();
  String _ageUnit = 'Years';
  String _species = 'Cow';
  String _breed = 'Gir';
  String _gender = 'Female';

  // Stage 3 state
  String _bodyCondition = 'Moderate';
  final Set<String> _selectedIssues = {};
  final TextEditingController _notesCtrl = TextEditingController();

  String? _validationError;
  bool _isSubmitting = false;
  final _animalRepository = BackendAnimalRepository();

  @override
  void dispose() {
    _scrollController.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _tagCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    if (_currentStage > 0) {
      setState(() {
        _currentStage--;
        _validationError = null;
      });
      _scrollToTop();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    if (_currentStage == 1) {
      final ageVal = double.tryParse(_ageCtrl.text.trim());
      if (_ageCtrl.text.trim().isEmpty || ageVal == null || ageVal <= 0) {
        setState(() {
          _validationError = 'Please enter a valid estimated age.';
        });
        return;
      }
      final wtText = _weightCtrl.text.trim();
      if (wtText.isNotEmpty) {
        final wtVal = double.tryParse(wtText);
        if (wtVal == null || wtVal <= 0) {
          setState(() {
            _validationError = 'Please enter a valid weight in Kg.';
          });
          return;
        }
      }
    }

    if (_currentStage < 2) {
      setState(() {
        _currentStage++;
        _validationError = null;
      });
      _scrollToTop();
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_photoPaths.length >= 5) return;
    try {
      final picker = ImagePicker();
      if (source == ImageSource.gallery) {
        final picked = await picker.pickMultiImage(imageQuality: 80);
        if (picked.isNotEmpty && mounted) {
          setState(() {
            for (final file in picked) {
              if (_photoPaths.length < 5 && !_photoPaths.contains(file.path)) {
                _photoPaths.add(file.path);
              }
            }
          });
        }
      } else {
        final picked = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (picked != null && mounted) {
          setState(() {
            if (_photoPaths.length < 5) {
              _photoPaths.add(picked.path);
            }
          });
        }
      }
    } catch (_) {}
  }

  void _showPhotoSourcePicker(bool isDark) {
    if (_photoPaths.length >= 5) return;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_camera_rounded,
                  color: Brand.green,
                ),
                title: const Text('Take Photo with Camera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: Brand.green,
                ),
                title: const Text('Choose from Gallery (up to 5)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _deriveInitialStatus() {
    if (_bodyCondition == 'Poor' || _selectedIssues.isNotEmpty) {
      return 'Under Treatment';
    }
    if (_bodyCondition == 'Moderate') {
      return 'Recovery';
    }
    return 'Healthy';
  }

  Future<void> _submitAnimal() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    final rawName = _nameCtrl.text.trim();
    final animalName = rawName.isNotEmpty
        ? rawName
        : '${_intakeType.split(' ').first} $_species';

    final ageNum = _ageCtrl.text.trim().isNotEmpty ? _ageCtrl.text.trim() : '3';
    final unitLower = _ageUnit.toLowerCase();
    final formattedAge = ageNum == '1'
        ? '1 ${unitLower.endsWith('s') ? unitLower.substring(0, unitLower.length - 1) : unitLower}'
        : '$ageNum $unitLower';

    final weightStr = _weightCtrl.text.trim();
    final derivedStatus = _deriveInitialStatus();
    final issuesList = _selectedIssues.isEmpty
        ? 'None reported'
        : _selectedIssues.join(', ');
    final extraNotes = _notesCtrl.text.trim();

    final noteParts = <String>[
      'Intake: $_intakeType',
      if (weightStr.isNotEmpty) 'Weight: $weightStr kg',
      'Body Condition: $_bodyCondition',
      'Visible Issues: $issuesList',
      if (_photoPaths.isNotEmpty)
        'Photos selected locally; secure upload is unavailable',
      if (extraNotes.isNotEmpty) 'Notes: $extraNotes',
    ];

    final now = DateTime.now();
    final todayStr = '${now.day}/${now.month}/${now.year}';
    final initialActivity = AnimalActivity(
      title:
          'Initial Intake Health Check ($_intakeType) • Body: $_bodyCondition${_selectedIssues.isNotEmpty ? ' • Issues: $issuesList' : ''}',
      date: todayStr,
      status: derivedStatus,
      type: ActivityType.health,
    );

    final newAnimal = Animal(
      id: 'GSH-${now.millisecondsSinceEpoch}',
      name: animalName,
      species: _species,
      breed: _breed,
      age: formattedAge,
      gender: _gender,
      tagNumber: _tagCtrl.text.trim().isNotEmpty ? _tagCtrl.text.trim() : null,
      status: derivedStatus,
      weightKg: double.tryParse(weightStr),
      photoUrl: _photoPaths.isNotEmpty
          ? _photoPaths.first
          : 'assets/images/onboarding_preventive_care.png',
      notes: noteParts.join(' • '),
      activities: [initialActivity],
    );

    setState(() => _isSubmitting = true);
    try {
      final saved = await _animalRepository.create(newAnimal);
      final tag = _tagCtrl.text.trim();
      if (tag.isNotEmpty) {
        try {
          await _animalRepository.addIdentifier(
            animal: saved,
            type: 'EAR_TAG',
            value: tag,
            primary: true,
          );
        } on BackendApiException catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Animal saved, but its ear tag could not be added: ${error.message}',
                ),
              ),
            );
          }
        }
      }
      if (mounted) Navigator.pop(context, saved);
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EBE6);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    return PopScope(
      canPop: _currentStage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStage > 0) {
          _goBack();
        }
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: _goBack,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          title: Text(
            'Animal Intake',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // 3-Stage Numbered Stepper Indicator (1 — 2 — 3)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 6, 28, 16),
                child: _buildStepIndicator(isDark),
              ),

              // Active Stage Form Body
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_currentStage == 0)
                        _buildStage1IntakeTypeAndPhotos(
                          isDark: isDark,
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          muted: muted,
                        )
                      else if (_currentStage == 1)
                        _buildStage2AnimalDetails(
                          isDark: isDark,
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          muted: muted,
                        )
                      else
                        _buildStage3InitialHealthCheck(
                          isDark: isDark,
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          muted: muted,
                        ),
                      if (_validationError != null) ...[
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            _validationError!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.red.shade600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Full-Width Bottom CTA Button ("Next" on Stages 1 & 2, "Add Animal" on Stage 3)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: Key(
                      _currentStage < 2
                          ? 'intake_next_btn'
                          : 'intake_submit_btn',
                    ),
                    onPressed: _isSubmitting
                        ? null
                        : (_currentStage < 2 ? _goNext : _submitAnimal),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF15803D),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shadowColor: Brand.forest.withValues(alpha: 0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _currentStage < 2 ? 'Next' : 'Add Animal',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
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

  Widget _buildStepIndicator(bool isDark) {
    final lineColor = isDark ? Brand.darkBorder : const Color(0xFFD7E9DC);
    return Row(
      key: const Key('intake_stepper_bar'),
      children: [
        Expanded(child: Container(height: 2, color: lineColor)),
        _stepCircle(stepNumber: 1, isDark: isDark),
        Expanded(
          flex: 2,
          child: Container(
            height: 2,
            color: _currentStage >= 1 ? const Color(0xFF15803D) : lineColor,
          ),
        ),
        _stepCircle(stepNumber: 2, isDark: isDark),
        Expanded(
          flex: 2,
          child: Container(
            height: 2,
            color: _currentStage >= 2 ? const Color(0xFF15803D) : lineColor,
          ),
        ),
        _stepCircle(stepNumber: 3, isDark: isDark),
        Expanded(child: Container(height: 2, color: lineColor)),
      ],
    );
  }

  Widget _stepCircle({required int stepNumber, required bool isDark}) {
    final index = stepNumber - 1;
    final isActive = _currentStage == index;
    final isCompleted = _currentStage > index;

    final bgColor = isActive
        ? const Color(0xFF15803D)
        : (isDark ? Brand.darkPale : const Color(0xFFD8F0DF));
    final textColor = isActive
        ? Colors.white
        : (isDark ? const Color(0xFF86EFAC) : Brand.forest);

    return GestureDetector(
      onTap: () {
        if (index < _currentStage) {
          FocusScope.of(context).unfocus();
          setState(() {
            _currentStage = index;
            _validationError = null;
          });
          _scrollToTop();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: isCompleted
              ? Border.all(color: const Color(0xFF15803D), width: 1.5)
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          '$stepNumber',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // STAGE 1: Intake Type (Rescue / Stray, Surrender, Transfer, Donated) + Photos
  // ===========================================================================
  Widget _buildStage1IntakeTypeAndPhotos({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Intake Type',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < _intakeTypes.length; i++) ...[
                _buildIntakeRadioRow(
                  label: _intakeTypes[i],
                  isDark: isDark,
                  titleColor: titleColor,
                ),
                if (i < _intakeTypes.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: border.withValues(alpha: 0.7),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Add Photos (max 5) Card matching Image 1
        Material(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('intake_add_photos_card'),
            onTap: () => _showPhotoSourcePicker(isDark),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: Column(
                children: [
                  Icon(
                    Icons.photo_camera_rounded,
                    size: 42,
                    color: isDark
                        ? const Color(0xFF4ADE80)
                        : const Color(0xFF15803D),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add Photos',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _photoPaths.isEmpty
                        ? '(max 5)'
                        : '${_photoPaths.length} / 5 photos added',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  if (_photoPaths.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 68,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _photoPaths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final path = _photoPaths[idx];
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: File(path).existsSync()
                                    ? Image.file(
                                        File(path),
                                        width: 68,
                                        height: 68,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 68,
                                        height: 68,
                                        color: Brand.pale,
                                        child: const Icon(
                                          Icons.image_rounded,
                                          color: Brand.green,
                                        ),
                                      ),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _photoPaths.removeAt(idx)),
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: const BoxDecoration(
                                      color: Colors.redAccent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIntakeRadioRow({
    required String label,
    required bool isDark,
    required Color titleColor,
  }) {
    final selected = _intakeType == label;
    final activeGreen = isDark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);

    return InkWell(
      onTap: () => setState(() => _intakeType = label),
      child: Container(
        color: selected
            ? activeGreen.withValues(alpha: isDark ? 0.12 : 0.06)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? activeGreen : const Color(0xFF15803D),
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: selected
                  ? Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: activeGreen,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: titleColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // STAGE 2: Animal Details (Name, Estimated Age, Species/Breed, Gender, Weight)
  // ===========================================================================
  Widget _buildStage2AnimalDetails({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    final fieldFill = isDark ? Brand.darkSurface : const Color(0xFFFBFDFB);
    final breeds = _breedsBySpecies[_species] ?? const ['Gir', 'Desi'];
    final activeBreed = breeds.contains(_breed) ? _breed : breeds.first;

    InputDecoration boxDecoration({String? hint, String? label}) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: fieldFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF15803D), width: 1.5),
        ),
      );
    }

    Widget labelChip(String text) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: fieldFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Animal Details',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Name (Optional)
              TextField(
                controller: _nameCtrl,
                decoration: boxDecoration(
                  label: 'Name (Optional)',
                  hint: 'e.g. Gauri, Rani, Moti',
                ),
              ),
              const SizedBox(height: 12),

              // 2. Estimated Age | [ 3 ] | [ Years v ]
              Row(
                children: [
                  Expanded(flex: 5, child: labelChip('Estimated Age')),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: const Key('intake_age_field'),
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: titleColor,
                      ),
                      decoration: boxDecoration(hint: '3'),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: DropdownButtonFormField<String>(
                      initialValue: _ageUnit,
                      isExpanded: true,
                      decoration: boxDecoration(),
                      items: _ageUnits
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _ageUnit = v ?? 'Years'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Species & Breed
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: const Key('intake_species_dropdown'),
                      initialValue: _species,
                      isExpanded: true,
                      decoration: boxDecoration(label: 'Species'),
                      items: _speciesOptions
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _species = v;
                          final nextBreeds =
                              _breedsBySpecies[v] ?? const ['Desi'];
                          if (!nextBreeds.contains(_breed)) {
                            _breed = nextBreeds.first;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: const Key('intake_breed_dropdown'),
                      initialValue: activeBreed,
                      isExpanded: true,
                      decoration: boxDecoration(label: 'Breed'),
                      items: breeds
                          .map(
                            (b) => DropdownMenuItem(
                              value: b,
                              child: Text(b, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _breed = v ?? breeds.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4. Gender & Ear Tag (Optional)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 2, bottom: 5),
                          child: Text(
                            'Gender',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          key: const Key('intake_gender_dropdown'),
                          initialValue: _gender,
                          isExpanded: true,
                          decoration: boxDecoration(),
                          items: _genders
                              .map(
                                (g) =>
                                    DropdownMenuItem(value: g, child: Text(g)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _gender = v ?? 'Female'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 2, bottom: 5),
                          child: Text(
                            'Ear Tag (Optional)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                        ),
                        TextField(
                          controller: _tagCtrl,
                          decoration: boxDecoration(hint: 'e.g. MH-12-401'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 5. Weight (Kg) | [ 250 ]
              Row(
                children: [
                  Expanded(flex: 5, child: labelChip('Weight (Kg)')),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: TextField(
                      key: const Key('intake_weight_field'),
                      controller: _weightCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: titleColor,
                      ),
                      decoration: boxDecoration(hint: '250'),
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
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

  // ===========================================================================
  // STAGE 3: Initial Health Check (Body Condition, Visible Issues, Notes)
  // ===========================================================================
  Widget _buildStage3InitialHealthCheck({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    final activeGreen = isDark
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);
    final activeBg = isDark ? const Color(0xFF102A1E) : const Color(0xFFE7F9EC);
    final pillIdleBg = isDark ? Brand.darkSurface : const Color(0xFFF3F6F4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Initial Health Check',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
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
              // 1. Body Condition: Good | Moderate | Poor
              Text(
                'Body Condition',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < _bodyConditions.length; i++) ...[
                    Expanded(
                      child: _buildConditionPill(
                        label: _bodyConditions[i],
                        selected: _bodyCondition == _bodyConditions[i],
                        activeGreen: activeGreen,
                        activeBg: activeBg,
                        idleBg: pillIdleBg,
                        border: border,
                        titleColor: titleColor,
                      ),
                    ),
                    if (i < _bodyConditions.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 18),

              // 2. Visible Issues: Skin | Injury | Lameness (multi-select)
              Text(
                'Visible Issues',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: muted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (int i = 0; i < _visibleIssueOptions.length; i++) ...[
                    Expanded(
                      child: _buildIssueChip(
                        label: _visibleIssueOptions[i],
                        selected: _selectedIssues.contains(
                          _visibleIssueOptions[i],
                        ),
                        activeGreen: activeGreen,
                        activeBg: activeBg,
                        idleBg: pillIdleBg,
                        border: border,
                        titleColor: titleColor,
                      ),
                    ),
                    if (i < _visibleIssueOptions.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 18),

              // 3. Notes
              Text(
                'Notes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('intake_notes_field'),
                controller: _notesCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Multiple small skin lesions observed.',
                  filled: true,
                  fillColor: isDark
                      ? Brand.darkSurface
                      : const Color(0xFFFBFDFB),
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF15803D),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConditionPill({
    required String label,
    required bool selected,
    required Color activeGreen,
    required Color activeBg,
    required Color idleBg,
    required Color border,
    required Color titleColor,
  }) {
    return Material(
      color: selected ? activeBg : idleBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? activeGreen : border,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _bodyCondition = label),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 16,
                color: selected
                    ? activeGreen
                    : titleColor.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? activeGreen : titleColor,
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

  Widget _buildIssueChip({
    required String label,
    required bool selected,
    required Color activeGreen,
    required Color activeBg,
    required Color idleBg,
    required Color border,
    required Color titleColor,
  }) {
    return Material(
      color: selected ? activeBg : idleBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: selected ? activeGreen : border,
          width: selected ? 1.3 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            if (selected) {
              _selectedIssues.remove(label);
            } else {
              _selectedIssues.add(label);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? activeGreen : titleColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
