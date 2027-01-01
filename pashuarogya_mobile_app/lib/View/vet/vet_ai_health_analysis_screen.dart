import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_case_detail_model.dart';
import 'vet_clinical_video_player.dart';

class _ClinicalImageItem {
  const _ClinicalImageItem({required this.label, this.filePath});

  final String label;
  final String? filePath;
}

/// Collects clinical inputs without presenting unverified AI-generated findings.
class VetAiHealthAnalysisScreen extends StatefulWidget {
  const VetAiHealthAnalysisScreen({required this.caseData, super.key});

  final VetCaseDetailData caseData;

  @override
  State<VetAiHealthAnalysisScreen> createState() =>
      _VetAiHealthAnalysisScreenState();
}

class _VetAiHealthAnalysisScreenState extends State<VetAiHealthAnalysisScreen> {
  static const List<String> _tabs = ['Image', 'Video', 'Symptoms', 'Summary'];

  static const Map<String, List<String>> _symptomGroups = {
    'Skin & External': [
      'Skin Nodules / Lesions',
      'Redness / Crusting',
      'Superficial Lymph Swelling',
    ],
    'General & Fever': [
      'High Fever (>103°F)',
      'Reduced Appetite',
      'Lethargy / Reduced Activity',
      'Recumbency / Weakness',
    ],
    'Limbs & Mobility': [
      'Hind Limb Joint Swelling',
      'Lameness / Limping',
      'Hoof Heat / Tenderness',
    ],
    'Digestive, Respiratory & Production': [
      'Left Flank Bloat',
      'Nasal / Eye Discharge',
      'Drop in Milk Yield',
      'Post-Calving Discharge',
    ],
  };

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _heartRateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  int _selectedTabIndex = 0;
  int _selectedImageIndex = 0;
  final List<_ClinicalImageItem> _images = [];
  final Set<String> _selectedSymptoms = {};

  String? _selectedVideoFilePath;
  String _videoTitle = 'No video selected';

  @override
  void initState() {
    super.initState();
    _tempController.text = widget.caseData.vitals['Rectal Temp'] ?? '';
    _heartRateController.text = widget.caseData.vitals['Heart Rate'] ?? '';
    _notesController.text = widget.caseData.farmerDescription;
  }

  @override
  void dispose() {
    _tempController.dispose();
    _heartRateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      setState(() {
        _images.insert(
          0,
          _ClinicalImageItem(
            label: source == ImageSource.camera
                ? 'Live Capture'
                : 'Uploaded Photo',
            filePath: picked.path,
          ),
        );
        _selectedImageIndex = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Image added on this screen only. It has not been uploaded or analyzed.',
          ),
        ),
      );
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera or gallery is unavailable on this device.'),
        ),
      );
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    try {
      final picked = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 45),
      );
      if (picked == null || !mounted) return;

      setState(() {
        _selectedVideoFilePath = picked.path;
        _videoTitle = source == ImageSource.camera
            ? 'Doctor Live Exam Video'
            : 'Uploaded Livestock Video';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Video added on this screen only. It has not been uploaded or analyzed.',
          ),
        ),
      );
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Video capture or selection is unavailable on this device.',
          ),
        ),
      );
    }
  }

  void _showAnalysisUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'AI analysis is unavailable until the authenticated backend service is configured.',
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
        centerTitle: true,
        title: Text(
          AppLanguage.t('AI Health Analysis'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 19,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'AI analysis unavailable',
            icon: Icon(
              Icons.refresh_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            onPressed: _showAnalysisUnavailable,
          ),
        ],
      ),
      body: Column(
        children: [
          // Top 4 Pill Tabs: Image | Video | Symptoms | Summary (Matches Reference Image 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = _selectedTabIndex == i;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < _tabs.length - 1 ? 6 : 0,
                    ),
                    child: GestureDetector(
                      key: Key('ai_analysis_tab_$i'),
                      onTap: () => setState(() => _selectedTabIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                    ? const Color(0xFF15803D)
                                    : Brand.forest)
                              : (isDark ? Brand.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? (isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.forest)
                                : (isDark
                                      ? Brand.darkBorder
                                      : const Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          AppLanguage.t(_tabs[i]),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? Colors.white
                                : (isDark
                                      ? Brand.darkText
                                      : const Color(0xFF475569)),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_selectedTabIndex == 0) _buildImageTab(isDark),
                      if (_selectedTabIndex == 1) _buildVideoTab(isDark),
                      if (_selectedTabIndex == 2) _buildSymptomsTab(isDark),
                      if (_selectedTabIndex == 3) _buildSummaryTab(isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TAB 1: IMAGE (Exact Visual Layout of Reference Image 1 + Working Camera/Gallery Upload)
  Widget _buildImageTab(bool isDark) {
    final activeImage = _images.isEmpty ? null : _images[_selectedImageIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero Clinical Image with Red AI Detection Bounding Boxes
        AspectRatio(
          aspectRatio: 16 / 10,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Brand.darkBorder : const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, _) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _renderImageItem(activeImage, isDark),

                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'AI overlay unavailable',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Bottom-right Capture / Upload Photo Actions
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Row(
                        children: [
                          _overlayActionPill(
                            icon: Icons.camera_alt_rounded,
                            label: AppLanguage.t('Camera'),
                            onTap: () => _pickImage(ImageSource.camera),
                          ),
                          const SizedBox(width: 6),
                          _overlayActionPill(
                            icon: Icons.photo_library_rounded,
                            label: AppLanguage.t('Gallery'),
                            onTap: () => _pickImage(ImageSource.gallery),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Never label an image as analyzed until a backend result is available.
        Material(
          color: isDark ? Brand.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _selectedTabIndex = 3),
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
                      Icons.verified_user_outlined,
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
                          'No AI findings generated',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Image analysis requires the configured backend service.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // No differential or diagnosis is inferred by the client.
        Text(
          'AI Findings',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.ink,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'No results are available. The app does not generate diagnoses or treatment advice.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            color: isDark ? Brand.darkMuted : Brand.muted,
          ),
        ),
        const SizedBox(height: 12),

        if (_images.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_images.length, (i) {
              final item = _images[i];
              return SizedBox(
                width: 96,
                child: GestureDetector(
                  key: Key('ai_image_thumb_$i'),
                  onTap: () => setState(() => _selectedImageIndex = i),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _renderImageItem(item, isDark),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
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
              );
            }),
          ),
      ],
    );
  }

  Widget _renderImageItem(_ClinicalImageItem? item, bool isDark) {
    if (item == null) {
      return _fallbackImageBox(isDark);
    }
    if (item.filePath != null) {
      return Image.file(
        File(item.filePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackImageBox(isDark),
      );
    }
    return _fallbackImageBox(isDark);
  }

  Widget _fallbackImageBox(bool isDark) {
    return Container(
      color: isDark ? Brand.darkPale : Brand.pale,
      child: Icon(
        Icons.pets_rounded,
        size: 38,
        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
      ),
    );
  }

  Widget _overlayActionPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TAB 2: VIDEO (Working Video Upload/Record + Playable Player + AI Motion Analysis)
  Widget _buildVideoTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upload / Record Controls Card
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
              Row(
                children: [
                  Icon(
                    Icons.videocam_rounded,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Livestock Gait & Breathing Video Input',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _selectedVideoFilePath != null
                    ? 'Added locally: $_videoTitle • Not uploaded or analyzed'
                    : 'No video attached. Uploading a video does not analyze it.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Brand.darkMuted : Brand.muted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickVideo(ImageSource.camera),
                      icon: const Icon(
                        Icons.fiber_manual_record_rounded,
                        size: 15,
                        color: Colors.redAccent,
                      ),
                      label: Text(
                        AppLanguage.t('Record Video'),
                        style: const TextStyle(fontSize: 12),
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
                      onPressed: () => _pickVideo(ImageSource.gallery),
                      icon: const Icon(Icons.video_library_rounded, size: 15),
                      label: Text(
                        AppLanguage.t('Upload Video'),
                        style: const TextStyle(fontSize: 12),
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
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Playable Clinical Examination Video Player
        VetClinicalVideoPlayer(
          videoAssetPath: '',
          videoFilePath: _selectedVideoFilePath,
          videoTitle: _videoTitle,
          videoDescription:
              'Selected clinical video. No analysis has been generated.',
          isDark: isDark,
        ),
        const SizedBox(height: 14),

        // Keep analysis status explicit until a backend result is available.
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
              Row(
                children: [
                  Icon(
                    Icons.analytics_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI Video Motion & Behavior Metrics',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _metricRow('Gait Symmetry', 'Not analyzed', isDark),
              _metricRow('Respiratory Pattern', 'Not analyzed', isDark),
              _metricRow('Rumen & Posture', 'Not analyzed', isDark),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('ai_run_video_analysis_btn'),
                  onPressed: _showAnalysisUnavailable,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                  label: Text(
                    AppLanguage.t('Run Video AI Analysis'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Brand.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 3: SYMPTOMS (Working Multi-System Symptom Chips + Vitals + Clinical Notes)
  Widget _buildSymptomsTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppLanguage.t('Select Observed Clinical Symptoms'),
                      style: TextStyle(
                        fontSize: 14.5,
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
                      color: isDark ? Brand.darkPale : Brand.pale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_selectedSymptoms.length} selected',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._symptomGroups.entries.map((group) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.key,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: group.value.map((symptom) {
                          final selected = _selectedSymptoms.contains(symptom);
                          return FilterChip(
                            label: Text(
                              symptom,
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            selected: selected,
                            onSelected: (val) {
                              setState(() {
                                if (val) {
                                  _selectedSymptoms.add(symptom);
                                } else {
                                  _selectedSymptoms.remove(symptom);
                                }
                              });
                            },
                            selectedColor: isDark
                                ? Brand.darkPale
                                : Brand.forest,
                            checkmarkColor: isDark
                                ? const Color(0xFF86EFAC)
                                : Colors.white,
                            backgroundColor: isDark
                                ? Brand.darkBg
                                : Brand.cream,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Colors.white)
                                  : (isDark ? Brand.darkText : Brand.ink),
                            ),
                            side: BorderSide(
                              color: selected
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Brand.forest)
                                  : (isDark ? Brand.darkBorder : Brand.border),
                            ),
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Vitals & Doctor Notes Input Card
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
                'Clinical Vitals & Doctor Notes',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('ai_temp_field'),
                      controller: _tempController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Rectal Temp (°F)',
                        isDense: true,
                        filled: true,
                        fillColor: isDark ? Brand.darkBg : Brand.cream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('ai_hr_field'),
                      controller: _heartRateController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Heart Rate (bpm)',
                        isDense: true,
                        filled: true,
                        fillColor: isDark ? Brand.darkBg : Brand.cream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('ai_notes_field'),
                controller: _notesController,
                maxLines: 3,
                minLines: 2,
                style: TextStyle(
                  color: isDark ? Colors.white : Brand.ink,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  labelText: 'Doctor Examination Notes',
                  filled: true,
                  fillColor: isDark ? Brand.darkBg : Brand.cream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('ai_analyze_symptoms_btn'),
                  onPressed: _showAnalysisUnavailable,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                  label: Text(
                    AppLanguage.t('Analyze Symptoms & Generate Summary'),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Brand.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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

  // TAB 4: SUMMARY (Inputs are shown without inventing clinical findings.)
  Widget _buildSummaryTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI results are unavailable until a real backend response exists.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Brand.darkBorder : Brand.border,
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI analysis unavailable',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'No diagnosis, risk score, or treatment recommendation has been generated. Configure and verify the authenticated backend AI service before enabling this workflow.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: isDark ? Brand.darkText : Brand.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Multimodal Input Coverage Card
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
                'Clinical Inputs (Not Submitted)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 10),
              _evidenceRow(
                icon: Icons.image_rounded,
                title: 'Image',
                subtitle: _images.isEmpty
                    ? 'No image selected'
                    : '${_images.length} image(s) added locally • Not uploaded or analyzed',
                isDark: isDark,
              ),
              _evidenceRow(
                icon: Icons.videocam_rounded,
                title: 'Video',
                subtitle: _selectedVideoFilePath == null
                    ? 'No video selected'
                    : 'Added locally • Not uploaded or analyzed',
                isDark: isDark,
              ),
              _evidenceRow(
                icon: Icons.fact_check_rounded,
                title: 'Symptoms & Vitals',
                subtitle:
                    '${_selectedSymptoms.length} symptoms • Temp: ${_tempController.text.trim()} • HR: ${_heartRateController.text.trim()}',
                isDark: isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Never show client-generated treatment advice.
        Container(
          padding: const EdgeInsets.all(14),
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
                    Icons.info_outline_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Treatment recommendations',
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
                'No treatment recommendation is available. A qualified veterinarian must make clinical decisions.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        ElevatedButton.icon(
          key: const Key('ai_save_to_case_report_btn'),
          onPressed: null,
          icon: const Icon(Icons.block_rounded, size: 18),
          label: Text(
            AppLanguage.t('Backend AI service not configured'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? const Color(0xFF15803D) : Brand.forest,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _evidenceRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.pale,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 16,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
