import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_ai_repository.dart';
import '../../Services/backend_health_repository.dart';
import '../../Services/backend_media_repository.dart';
import 'ai_report_screen.dart';

/// Theme-aware colour set used across the AI Health Check screen.
class _Palette {
  _Palette(BuildContext context) : isDark = Brand.isDark(context);

  final bool isDark;

  Color get bg => isDark ? Brand.darkBg : Brand.cream;
  Color get surface => isDark ? Brand.darkCard : Colors.white;
  Color get border => isDark ? Brand.darkBorder : const Color(0xFFE5EAE7);
  Color get heading => isDark ? Colors.white : Brand.forest;
  Color get body => isDark ? const Color(0xFFCBD5E1) : Brand.ink;
  Color get muted => isDark ? Brand.darkMuted : Brand.muted;
  Color get accent => isDark ? const Color(0xFF86EFAC) : Brand.green;
  Color get softFill =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F3);
}

class HealthScreen extends StatefulWidget {
  const HealthScreen({this.onBack, super.key});
  final VoidCallback? onBack;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final _animalsController = AnimalsController();
  final _healthRepository = BackendHealthRepository();
  final _mediaRepository = BackendMediaRepository();
  final _aiRepository = BackendAiRepository();
  String? _selectedAnimal;
  String? _draftCaseId;
  String? _draftCaseNumber;
  final Set<String> _persistedSymptoms = {};
  bool _isSubmitting = false;

  XFile? _photo;
  XFile? _video;

  final Set<String> _selectedSymptoms = {};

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

  static const _photoColor = Color(0xFF059669);
  static const _videoColor = Color(0xFF4F46E5);
  static const _voiceColor = Color(0xFFD97706);
  static const _symptomColor = Color(0xFFE11D48);

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (_animalsController.animals.isNotEmpty) {
      final animal = _animalsController.animals.first;
      _selectedAnimal = animal.backendId ?? animal.id;
    }
    _animalsController.addListener(_onAnimalsChanged);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onAnimalsChanged);
    super.dispose();
  }

  void _onAnimalsChanged() {
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Derived data
  // ---------------------------------------------------------------------------

  Animal? get _currentAnimal {
    final list = _animalsController.animals;
    if (list.isEmpty) return null;
    if (_selectedAnimal != null) {
      for (final a in list) {
        if (a.backendId == _selectedAnimal || a.id == _selectedAnimal) {
          return a;
        }
      }
    }
    return list.first;
  }

  int get _inputCount => [
    _photo != null,
    _video != null,
    _selectedSymptoms.isNotEmpty,
  ].where((ready) => ready).length;

  // ---------------------------------------------------------------------------
  // Input capture
  // ---------------------------------------------------------------------------

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _takePhoto() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          _showMessage(
            'Camera permission required to capture livestock photo.',
          );
        }
        return;
      }
      final f = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 82,
        maxWidth: 1400,
      );
      if (f != null && mounted) setState(() => _photo = f);
    } catch (_) {
      if (mounted) _showMessage('Camera access required. Check permissions.');
    }
  }

  Future<void> _recordVideo() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          _showMessage('Camera permission required to record gait video.');
        }
        return;
      }
      final v = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 15),
      );
      if (v != null && mounted) setState(() => _video = v);
    } catch (_) {
      if (mounted) {
        _showMessage('Video recording unavailable. Check camera permission.');
      }
    }
  }

  Future<void> _recordVoice() async {
    _showMessage(
      'Voice transcription is not configured. Please select observed symptoms manually.',
    );
  }

  void _openSymptomPicker() {
    if (_isSubmitting) {
      _showMessage('Please wait for the health case submission to finish.');
      return;
    }
    if (_draftCaseId != null) {
      _showMessage(
        'Finish saving symptoms for case ${_draftCaseNumber ?? _draftCaseId} before changing the selection.',
      );
      return;
    }
    final p = _Palette(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _sheetHandle(p)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select symptoms',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: p.heading,
                          ),
                        ),
                      ),
                      if (_selectedSymptoms.isNotEmpty)
                        _tag(
                          '${_selectedSymptoms.length} selected',
                          _symptomColor,
                          p,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose everything you have observed in the last 48 hours.',
                    style: TextStyle(fontSize: 12.5, color: p.muted),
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
                                    color: p.muted,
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
                                        alpha: p.isDark ? 0.22 : 0.1,
                                      ),
                                      backgroundColor: p.softFill,
                                      labelStyle: TextStyle(
                                        color: has ? _symptomColor : p.body,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      side: BorderSide(
                                        color: has ? _symptomColor : p.border,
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
                            minimumSize: const Size.fromHeight(50),
                            foregroundColor: p.heading,
                            side: BorderSide(color: p.border),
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
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _selectedSymptoms.isEmpty
                                ? 'Done'
                                : 'Apply (${_selectedSymptoms.length})',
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

  void _openAnimalPicker() {
    if (_draftCaseId != null || _isSubmitting) {
      _showMessage(
        'Finish submitting the current health case before selecting another animal.',
      );
      return;
    }
    final animals = _animalsController.animals;
    if (animals.isEmpty) return;
    final p = _Palette(context);
    final current = _currentAnimal;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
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
                Center(child: _sheetHandle(p)),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Select animal',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: p.heading,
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
                      final selected =
                          a.backendId == current?.backendId &&
                          current?.backendId != null;
                      return Material(
                        color: selected
                            ? p.accent.withValues(alpha: p.isDark ? 0.14 : 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: selected ? p.accent : p.border,
                            ),
                          ),
                          leading: _animalAvatar(a, p, radius: 20),
                          title: Text(
                            a.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: p.heading,
                            ),
                          ),
                          subtitle: Text(
                            _animalDetails(a),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: p.muted),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: p.accent,
                                )
                              : null,
                          onTap: () {
                            setState(
                              () => _selectedAnimal = a.backendId ?? a.id,
                            );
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

  void _showHowItWorks() {
    final p = _Palette(context);
    const steps = [
      (
        Icons.add_a_photo_rounded,
        'Capture',
        'Select media or enter symptoms for a health case.',
      ),
      (
        Icons.memory_rounded,
        'Analyze',
        'AI analysis is unavailable until the authenticated backend service is configured.',
      ),
      (
        Icons.assignment_turned_in_rounded,
        'Act',
        'Consult a qualified veterinarian for clinical decisions.',
      ),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surface,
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
              Center(child: _sheetHandle(p)),
              const SizedBox(height: 16),
              Text(
                'How AI Health Check works',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: p.heading,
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
                          color: p.accent.withValues(
                            alpha: p.isDark ? 0.16 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(steps[i].$1, color: p.accent, size: 20),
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
                                color: p.heading,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              steps[i].$3,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: p.muted,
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

  // ---------------------------------------------------------------------------
  // Analysis
  // ---------------------------------------------------------------------------

  Future<void> _onStartPressed() async {
    if (_isSubmitting) return;
    if (_selectedSymptoms.isEmpty) {
      _showMessage('Select observed symptoms to submit a health case.');
      return;
    }
    final animal = _currentAnimal;
    final animalId = animal?.backendId;
    if (animalId == null || animalId.isEmpty) {
      _showMessage(
        'This animal is not linked to a backend record. Load or register the animal before opening a case.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      if (_draftCaseId == null) {
        final response = await _healthRepository.createCase(
          animalId: animalId,
          chiefComplaint: _selectedSymptoms.join(', '),
        );
        if (!mounted) return;
        final caseId = response['id'];
        if (caseId is! String || caseId.trim().isEmpty) {
          throw const BackendApiException(
            code: 'INVALID_RESPONSE',
            message: 'The service did not return a health case reference.',
          );
        }
        _draftCaseId = caseId;
        _draftCaseNumber = response['caseNumber']?.toString();
      }

      final caseId = _draftCaseId!;
      for (final symptom in _selectedSymptoms) {
        if (_persistedSymptoms.contains(symptom)) continue;
        await _healthRepository.addSymptom(caseId: caseId, label: symptom);
        _persistedSymptoms.add(symptom);
        if (!mounted) return;
      }

      final photo = _photo;
      final video = _video;
      if (photo != null) {
        await _mediaRepository.uploadCaseMedia(caseId: caseId, file: photo);
        if (!mounted) return;
        setState(() => _photo = null);
      }
      if (video != null) {
        await _mediaRepository.uploadCaseMedia(caseId: caseId, file: video);
        if (!mounted) return;
        setState(() => _video = null);
      }

      final analysisType = photo != null || video != null
          ? 'TRIAGE'
          : 'SYMPTOM_REVIEW';
      Map<String, Object?>? aiJob;
      try {
        aiJob = await _aiRepository.submit(
          caseId: caseId,
          analysisType: analysisType,
        );
      } on BackendApiException catch (error) {
        if (error.statusCode == 503) {
          aiJob = null;
        } else {
          rethrow;
        }
      }

      final caseReference = _draftCaseNumber ?? caseId;
      if (!mounted) return;
      setState(() {
        _draftCaseId = null;
        _draftCaseNumber = null;
        _persistedSymptoms.clear();
        _selectedSymptoms.clear();
      });
      if (mounted) {
        _showMessage(
          'Health case $caseReference was submitted for veterinary review.'
          '${photo != null || video != null ? ' Selected media was uploaded.' : ''}'
          '${aiJob == null ? ' AI analysis is currently unavailable.' : ' AI analysis was queued.'}',
        );
      }
      final jobId = aiJob?['id']?.toString();
      if (mounted && jobId != null && jobId.isNotEmpty) {
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => AiReportScreen(caseId: caseId, jobId: jobId),
          ),
        );
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        final mediaFailure = error.code.contains('MEDIA');
        _showMessage(
          mediaFailure
              ? 'Case ${_draftCaseNumber ?? _draftCaseId} exists, but selected media was not uploaded. Retry to upload the remaining media. ${error.message}'
              : _draftCaseId == null
              ? error.message
              : 'Case ${_draftCaseNumber ?? _draftCaseId} exists, but some symptoms were not saved. Retry to save the remaining symptoms. ${error.message}',
        );
      }
    } on Object {
      if (mounted) {
        _showMessage(
          _draftCaseId == null
              ? 'The health case could not be submitted. Please try again.'
              : 'Case ${_draftCaseNumber ?? _draftCaseId} exists, but some symptoms were not saved. Retry to save the remaining symptoms.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final p = _Palette(context);
    final animal = _currentAnimal;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: (widget.onBack != null || Navigator.canPop(context))
            ? 0
            : 20,
        title: Text(
          'AI Health Check',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: p.heading,
          ),
        ),
        leading: (widget.onBack != null || Navigator.canPop(context))
            ? IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: p.heading),
                tooltip: 'Back',
                onPressed: () {
                  if (widget.onBack != null) {
                    widget.onBack!();
                  } else if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              )
            : null,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline_rounded, color: p.heading),
            tooltip: 'How it works',
            onPressed: _showHowItWorks,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          _buildHeroCard(p),
          const SizedBox(height: 18),
          _sectionLabel('Patient', p),
          const SizedBox(height: 8),
          _buildPatientCard(animal, p),
          const SizedBox(height: 22),
          _buildProgressHeader(p),
          const SizedBox(height: 12),
          _buildInputGrid(p),
          if (_selectedSymptoms.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildSymptomSummary(p),
          ],
          const SizedBox(height: 18),
          _buildDisclaimer(p),
        ],
      ),
      bottomNavigationBar: _buildCtaBar(p),
    );
  }

  Widget _buildHeroCard(_Palette p) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p.isDark
              ? const [Color(0xFF0B3B2A), Color(0xFF14532D)]
              : const [Brand.forest, Brand.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: p.isDark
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
                  'Select media or symptoms, then consult a qualified veterinarian.',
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
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: const Icon(
              Icons.biotech_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(Animal? animal, _Palette p) {
    if (animal == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Icon(Icons.pets_rounded, color: p.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No animals registered yet. Add an animal from the Animals tab to start a health check.',
                style: TextStyle(fontSize: 12.5, color: p.muted, height: 1.4),
              ),
            ),
          ],
        ),
      );
    }

    final healthy = animal.isHealthy;
    final statusColor = healthy
        ? const Color(0xFF16A34A)
        : const Color(0xFFD97706);

    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _openAnimalPicker,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              _animalAvatar(animal, p, radius: 22),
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
                              color: p.heading,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _tag(animal.status, statusColor, p),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _animalDetails(animal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: p.softFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: p.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader(_Palette p) {
    final count = _inputCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _sectionLabel('Inputs captured locally', p)),
            Text(
              '$count of 3 added',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: p.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: count / 3,
            minHeight: 6,
            backgroundColor: p.border,
            valueColor: AlwaysStoppedAnimation<Color>(p.accent),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.insights_rounded, size: 14, color: p.muted),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                'Input count only; it does not represent diagnostic accuracy.',
                style: TextStyle(fontSize: 11.5, color: p.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputGrid(_Palette p) {
    final tiles = <Widget>[
      _inputTile(
        p: p,
        icon: Icons.camera_alt_rounded,
        color: _photoColor,
        title: 'Take Photo',
        subtitle: _photo == null
            ? 'Skin, wounds, swelling'
            : 'Selected locally • Not uploaded',
        hint: 'Optional',
        isReady: _photo != null,
        onTap: _takePhoto,
      ),
      _inputTile(
        p: p,
        icon: Icons.videocam_rounded,
        color: _videoColor,
        title: 'Record Video',
        subtitle: _video == null
            ? 'Gait, posture, activity'
            : 'Selected locally • Not uploaded',
        hint: 'Optional',
        isReady: _video != null,
        onTap: _recordVideo,
      ),
      _inputTile(
        p: p,
        icon: Icons.mic_rounded,
        color: _voiceColor,
        title: 'Record Voice',
        subtitle: 'Voice transcription not configured',
        hint: 'Unavailable',
        isReady: false,
        onTap: _recordVoice,
      ),
      _inputTile(
        p: p,
        icon: Icons.checklist_rounded,
        color: _symptomColor,
        title: 'Select Symptoms',
        subtitle: _selectedSymptoms.isEmpty
            ? 'Choose from clinical list'
            : '${_selectedSymptoms.length} symptom${_selectedSymptoms.length == 1 ? '' : 's'} selected',
        hint: 'Recommended',
        isReady: _selectedSymptoms.isNotEmpty,
        onTap: _openSymptomPicker,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 290) {
          return Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                tiles[i],
              ],
            ],
          );
        }
        Widget row(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const SizedBox(width: 12),
              Expanded(child: b),
            ],
          ),
        );
        return Column(
          children: [
            row(tiles[0], tiles[1]),
            const SizedBox(height: 12),
            row(tiles[2], tiles[3]),
          ],
        );
      },
    );
  }

  Widget _inputTile({
    required _Palette p,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String hint,
    required bool isReady,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isReady
          ? color.withValues(alpha: p.isDark ? 0.14 : 0.06)
          : p.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isReady ? color : p.border,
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
                          : color.withValues(alpha: p.isDark ? 0.2 : 0.1),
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
                    color: isReady ? color : p.muted.withValues(alpha: 0.7),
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
                  color: p.heading,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: p.muted, height: 1.3),
              ),
              const SizedBox(height: 12),
              _tag(isReady ? 'Added' : hint, isReady ? color : p.muted, p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSymptomSummary(_Palette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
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
                    color: p.heading,
                  ),
                ),
              ),
              InkWell(
                onTap: _openSymptomPicker,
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
                      color: p.accent,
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
                  color: p.body,
                ),
                backgroundColor: p.softFill,
                side: BorderSide(color: p.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                deleteIconColor: p.muted,
                visualDensity: VisualDensity.compact,
                onDeleted: () => setState(() => _selectedSymptoms.remove(s)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer(_Palette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.softFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, size: 16, color: p.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Symptom selections can be submitted as a health case for veterinary review. '
              'Selected photos and videos remain on this device and are not uploaded; AI analysis is unavailable. '
              'For emergencies call 1962.',
              style: TextStyle(fontSize: 11, color: p.muted, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaBar(_Palette p) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: p.bg,
          border: Border(
            top: BorderSide(color: p.border.withValues(alpha: 0.6)),
          ),
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            key: const Key('health_ai_analysis_btn'),
            onPressed: _isSubmitting ? null : _onStartPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: _inputCount == 0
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
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.medical_services_outlined, size: 20),
            label: Text(
              _isSubmitting
                  ? 'Submitting health case…'
                  : _draftCaseId == null
                  ? 'Submit for veterinary review'
                  : 'Save remaining symptoms',
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Small reusable pieces
  // ---------------------------------------------------------------------------

  Widget _sectionLabel(String text, _Palette p) => Text(
    text,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w900,
      color: p.heading,
    ),
  );

  Widget _tag(String text, Color color, _Palette p) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: p.isDark ? 0.22 : 0.1),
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

  Widget _sheetHandle(_Palette p) => Container(
    width: 40,
    height: 4,
    decoration: BoxDecoration(
      color: p.border,
      borderRadius: BorderRadius.circular(4),
    ),
  );

  Widget _animalAvatar(Animal a, _Palette p, {double radius = 22}) =>
      CircleAvatar(
        radius: radius,
        backgroundColor: p.accent.withValues(alpha: p.isDark ? 0.18 : 0.12),
        child: Text(
          a.name.isNotEmpty ? a.name.substring(0, 1).toUpperCase() : '?',
          style: TextStyle(
            fontSize: radius * 0.8,
            fontWeight: FontWeight.w900,
            color: p.accent,
          ),
        ),
      );

  String _animalDetails(Animal a) {
    final parts = <String>[
      a.species,
      if (a.breed.isNotEmpty) a.breed,
      if (a.age.isNotEmpty) a.age,
      if (a.tagNumber != null && a.tagNumber!.isNotEmpty) '#${a.tagNumber}',
    ];
    return parts.join(' • ');
  }
}
