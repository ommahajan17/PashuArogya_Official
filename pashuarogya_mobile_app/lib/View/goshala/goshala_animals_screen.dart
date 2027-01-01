import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import 'goshala_animal_hub_screen.dart';
import 'goshala_animal_intake_screen.dart';

/// Goshala Tab 1 — My Animals screen matching the shelter herd layout:
/// Centered "My Animals" header, horizontal filter pills (All, Healthy,
/// Treatment, Adoption), clean animal cards with square rounded photo,
/// Name, Species • Age, semantic status text, chevron arrow, and full-width
/// "+ Add Animal" green button at the bottom.
class GoshalaAnimalsScreen extends StatefulWidget {
  const GoshalaAnimalsScreen({this.state, this.onBack, super.key});

  final AppState? state;
  final VoidCallback? onBack;

  @override
  State<GoshalaAnimalsScreen> createState() => _GoshalaAnimalsScreenState();
}

class _GoshalaAnimalsScreenState extends State<GoshalaAnimalsScreen> {
  static const List<String> _filters = [
    'All',
    'Healthy',
    'Treatment',
    'Adoption',
  ];

  final AnimalsController _controller = AnimalsController();
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _controller.refreshFromBackend();
    _controller.addListener(_onAnimalsUpdated);
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimalsUpdated);
    super.dispose();
  }

  void _onAnimalsUpdated() {
    if (mounted) setState(() {});
  }

  static String _displayStatus(String rawStatus) {
    final s = rawStatus.toLowerCase().trim();
    if (s == 'adopted' || s.startsWith('adopted ')) return 'Adopted';
    if (s.contains('adoption') || s.contains('ready to adopt')) {
      return 'Adoption Ready';
    }
    if (s.contains('recover')) return 'Recovery';
    if (s.contains('treatment') ||
        s.contains('attention') ||
        s.contains('sick')) {
      return 'Under Treatment';
    }
    return 'Healthy';
  }

  static Color _statusColor(String displayStatus, bool isDark) {
    switch (displayStatus) {
      case 'Under Treatment':
        return isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      case 'Adopted':
        return isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
      case 'Recovery':
        return isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
      case 'Adoption Ready':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF15803D);
      default:
        return isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
    }
  }

  bool _matchesFilter(Animal animal) {
    final status = _displayStatus(animal.status);
    switch (_selectedFilter) {
      case 'Healthy':
        return status == 'Healthy' || status == 'Recovery';
      case 'Treatment':
        return status == 'Under Treatment';
      case 'Adoption':
        return status == 'Adoption Ready';
      default:
        return true;
    }
  }

  List<Animal> get _filteredAnimals =>
      _controller.animals.where(_matchesFilter).toList();

  Future<void> _openAddAnimalSheet(bool isDark) async {
    final added = await Navigator.push<Animal>(
      context,
      MaterialPageRoute(builder: (_) => const GoshalaAnimalIntakeScreen()),
    );

    if (added != null && mounted) {
      _controller.add(added);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${added.name} added to My Animals',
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
    }
  }

  void _openAnimalHub(Animal animal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GoshalaAnimalHubScreen(animal: animal, state: widget.state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE7EDE8);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);
    final list = _filteredAnimals;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: widget.onBack != null
            ? 0
            : NavigationToolbar.kMiddleSpacing,
        automaticallyImplyLeading: false,
        leading: widget.onBack != null
            ? IconButton(
                tooltip: 'Back',
                onPressed: widget.onBack,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              )
            : null,
        title: Text(
          AppLanguage.t('My Animals'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
      ),
      body: Column(
        children: [
          // Full-width Filter Pill Bar matching reference: All | Healthy | Treatment | Adoption
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              key: const Key('goshala_animals_filter_bar'),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : const Color(0xFFF2F5F2),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : const Color(0xFFE6ECE7),
                ),
              ),
              child: Row(
                children: [
                  for (final filter in _filters)
                    Expanded(
                      flex: filter == 'All' ? 2 : 3,
                      child: Material(
                        color: _selectedFilter == filter
                            ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 9,
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  filter,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: _selectedFilter == filter
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: _selectedFilter == filter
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
                    ),
                ],
              ),
            ),
          ),

          // Animal Cards List
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.pets_rounded,
                            size: 44,
                            color: muted.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No animals in $_selectedFilter',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap "+ Add Animal" below to register a shelter animal.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final animal = list[index];
                      final displayStatus = _displayStatus(animal.status);
                      final statusColor = _statusColor(displayStatus, isDark);

                      return Material(
                        color: cardBg,
                        elevation: isDark ? 0 : 0.8,
                        shadowColor: Colors.black.withValues(alpha: 0.06),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openAnimalHub(animal),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                _GoshalaAnimalThumbnail(
                                  animal: animal,
                                  size: 68,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        animal.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w800,
                                          color: titleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${animal.species} • ${animal.age}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: muted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        displayStatus,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 22,
                                  color: muted.withValues(alpha: 0.7),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Full-Width Bottom "+ Add Animal" CTA matching reference
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                key: const Key('goshala_my_animals_add_btn'),
                onPressed: () => _openAddAnimalSheet(isDark),
                icon: const Icon(Icons.add_rounded, size: 22),
                label: const Text(
                  'Add Animal',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: Brand.forest.withValues(alpha: 0.28),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Square rounded pastoral animal thumbnail (renders uploaded local photo if
/// available, otherwise frames the species-appropriate bundled illustration).
class _GoshalaAnimalThumbnail extends StatelessWidget {
  const _GoshalaAnimalThumbnail({required this.animal, this.size = 68});

  final Animal animal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = animal.photoUrl.trim();
    final isLocalFile =
        photo.isNotEmpty &&
        !photo.startsWith('assets/') &&
        !photo.startsWith('http') &&
        File(photo).existsSync();

    if (isLocalFile) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(
          File(photo),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    final sp = animal.species.toLowerCase();
    final name = animal.name.toLowerCase();
    late final String assetPath;
    late final Alignment alignment;
    late final double scale;

    if (sp.contains('buffalo')) {
      assetPath = 'assets/images/onboarding_preventive_care.png';
      alignment = const Alignment(0.56, 0.08);
      scale = 2.15;
    } else if (sp.contains('calf')) {
      assetPath = 'assets/images/onboarding_healthier_animals.png';
      alignment = const Alignment(-0.46, 0.56);
      scale = 2.4;
    } else if (name.contains('kali') ||
        animal.status.toLowerCase().contains('adoption')) {
      assetPath = 'assets/images/onboarding_better_care.png';
      alignment = const Alignment(-0.44, -0.04);
      scale = 2.25;
    } else if (sp.contains('goat') || sp.contains('sheep')) {
      assetPath = 'assets/images/onboarding_preventive_care.png';
      alignment = const Alignment(-0.72, 0.22);
      scale = 2.55;
    } else {
      assetPath = 'assets/images/onboarding_preventive_care.png';
      alignment = const Alignment(-0.52, 0.12);
      scale = 2.15;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: size,
        height: size,
        color: const Color(0xFFEAF7EE),
        child: Transform.scale(
          scale: scale,
          child: Image.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: alignment,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.pets_rounded, color: Brand.green, size: 30),
          ),
        ),
      ),
    );
  }
}
