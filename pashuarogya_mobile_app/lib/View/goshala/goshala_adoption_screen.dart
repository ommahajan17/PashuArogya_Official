import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_adoption_model.dart';
import '../animals/animal_profile_screen.dart';

/// Goshala Adoption & Rehoming Screen matching reference UI:
/// - 3-segment pill tab bar: Available | Requests | History
/// - Available: Live list of all animals with status "Adoption Ready" (plus "View"
///   button per card and bottom green "Add for Adoption" button)
/// - Requests: Incoming Farmer Adoption Requests with Approve & Adopt / Reject actions
/// - History: Complete persisted history of all adopted animals with certificate ID & follow-up tracking
class GoshalaAdoptionScreen extends StatefulWidget {
  const GoshalaAdoptionScreen({
    this.state,
    this.initialTabIndex = 0,
    super.key,
  });

  final AppState? state;
  final int initialTabIndex;

  @override
  State<GoshalaAdoptionScreen> createState() => _GoshalaAdoptionScreenState();
}

class _GoshalaAdoptionScreenState extends State<GoshalaAdoptionScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final AnimalsController _animalsController = AnimalsController();
  final GoshalaAdoptionRepository _adoptionRepo =
      GoshalaAdoptionRepository.instance;

  late int _selectedTabIndex;

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex.clamp(0, 2);
    _adoptionRepo.ensureAdoptionSeedAnimals(_animalsController);
    _animalsController.addListener(_onUpdated);
    _adoptionRepo.addListener(_onUpdated);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onUpdated);
    _adoptionRepo.removeListener(_onUpdated);
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  void _showCompactSnackBar(
    String message, {
    Color? backgroundColor,
    SnackBarAction? action,
  }) {
    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: backgroundColor ?? Brand.forest,
        duration: const Duration(seconds: 4),
        persist: false,
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: action != null
            ? const EdgeInsets.fromLTRB(14, 2, 6, 2)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        actionOverflowThreshold: 0.65,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: action,
      ),
    );
  }

  static String _fallbackAssetForSpecies(String species) {
    final s = species.toLowerCase();
    if (s.contains('calf')) {
      return 'assets/images/onboarding_healthier_animals.png';
    }
    if (s.contains('buffalo')) {
      return 'assets/images/onboarding_preventive_care.png';
    }
    return 'assets/images/onboarding_better_care.png';
  }

  static String _shortAdoptionSubtitle(Animal animal) {
    final raw = animal.notes.trim();
    if (raw.isNotEmpty) {
      return raw.length > 42 ? '${raw.substring(0, 42).trim()}…' : raw;
    }
    final s = animal.species.toLowerCase();
    if (s.contains('calf')) return 'Friendly & healthy';
    if (s.contains('buffalo')) return 'Suitable for adoption';
    return 'Calm & vaccinated';
  }

  Widget _buildAnimalThumbnail(String? photoUrl, String species, bool isDark) {
    final fallback = _fallbackAssetForSpecies(species);
    Widget imageWidget;
    if (photoUrl != null && photoUrl.trim().isNotEmpty) {
      final path = photoUrl.trim();
      if (path.startsWith('assets/')) {
        imageWidget = Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(fallback, fit: BoxFit.cover),
        );
      } else if (path.startsWith('http://') || path.startsWith('https://')) {
        imageWidget = Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(fallback, fit: BoxFit.cover),
        );
      } else if (File(path).existsSync()) {
        imageWidget = Image.file(
          File(path),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(fallback, fit: BoxFit.cover),
        );
      } else {
        imageWidget = Image.asset(fallback, fit: BoxFit.cover);
      }
    } else {
      imageWidget = Image.asset(fallback, fit: BoxFit.cover);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 68,
        height: 68,
        color: isDark ? Brand.darkSurface : const Color(0xFFEAFBF0),
        child: imageWidget,
      ),
    );
  }

  Future<void> _openAddForAdoptionSheet(bool isDark) async {
    final eligible =
        _adoptionRepo.getEligibleToMarkForAdoption(_animalsController);
    if (eligible.isEmpty) {
      _showCompactSnackBar(
        'All shelter animals are already Adoption Ready or Adopted.',
      );
      return;
    }

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddAnimalForAdoptionSheet(
        eligibleAnimals: eligible,
        isDark: isDark,
      ),
    );

    if (result != null && mounted) {
      final selectedAnimal = result['animal'] as Animal;
      final note = result['note'] as String?;
      _adoptionRepo.markAnimalAdoptionReady(
        selectedAnimal,
        _animalsController,
        adoptionSummary: note,
      );
      _showCompactSnackBar(
        '${selectedAnimal.name} is now Adoption Ready & listed in Available.',
      );
    }
  }

  Future<void> _openViewAnimalSheet(Animal animal, bool isDark) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildAnimalThumbnail(animal.photoUrl, animal.species, isDark),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          animal.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${animal.species} • ${animal.breed} • ${animal.age}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Brand.darkMuted : const Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF102A1E)
                                : const Color(0xFFE6F9EC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Adoption Ready',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF4ADE80)
                                  : const Color(0xFF0B6B2E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFF8FAF8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
                  ),
                ),
                child: Text(
                  animal.notes.trim().isNotEmpty
                      ? animal.notes.trim()
                      : 'Healthy, vaccinated, and suitable for verified farmer adoption.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? Colors.white70 : const Color(0xFF374151),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('adoption_view_full_record_btn'),
                      onPressed: () => Navigator.pop(ctx, 'full_record'),
                      icon: const Icon(Icons.badge_outlined, size: 18),
                      label: const Text(
                        'Full Record',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFF0B6B2E),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF166534)
                              : const Color(0xFF0B6B2E),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const Key('adoption_record_handover_btn'),
                      onPressed: () => Navigator.pop(ctx, 'handover'),
                      icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                      label: const Text(
                        'Mark Adopted',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B2E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  key: const Key('adoption_remove_listing_btn'),
                  onPressed: () => Navigator.pop(ctx, 'remove'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                  ),
                  child: const Text(
                    'Remove from Adoption Ready',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'full_record') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AnimalProfileScreen(
            animal: animal,
            isGoshalaView: true,
          ),
        ),
      );
    } else if (action == 'handover') {
      await _openDirectHandoverSheet(animal, isDark);
    } else if (action == 'remove') {
      _adoptionRepo.removeFromAdoption(animal, _animalsController);
      _showCompactSnackBar('${animal.name} removed from Adoption Ready.');
    }
  }

  Future<void> _openDirectHandoverSheet(Animal animal, bool isDark) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DirectAdoptionHandoverSheet(
        animal: animal,
        isDark: isDark,
      ),
    );

    if (result != null && mounted) {
      await _adoptionRepo.completeDirectAdoption(
        animal: animal,
        adopterName: result['name'] ?? 'Verified Farmer',
        adopterVillage: result['village'] ?? 'Pune',
        adopterPhone: result['phone'] ?? '+91 98000 00000',
        notes: result['notes'] ?? '',
        controller: _animalsController,
      );
      if (!mounted) return;
      _showCompactSnackBar(
        '${animal.name} adopted & recorded in History!',
        action: SnackBarAction(
          label: 'History',
          textColor: const Color(0xFF86EFAC),
          onPressed: () {
            if (mounted) setState(() => _selectedTabIndex = 2);
          },
        ),
      );
    }
  }

  Future<void> _approveFarmerRequest(GoshalaAdoptionRequest request) async {
    await _adoptionRepo.approveRequest(request, _animalsController);
    if (!mounted) return;
    _showCompactSnackBar(
      '${request.animalName} adopted by ${request.farmerName.split('(').first.trim()}!',
      action: SnackBarAction(
        label: 'View History',
        textColor: const Color(0xFF86EFAC),
        onPressed: () {
          if (mounted) setState(() => _selectedTabIndex = 2);
        },
      ),
    );
  }

  Future<void> _rejectFarmerRequest(GoshalaAdoptionRequest request) async {
    await _adoptionRepo.rejectRequest(request);
    if (!mounted) return;
    _showCompactSnackBar(
      'Adoption request ${request.id} rejected.',
      backgroundColor: Colors.red.shade700,
    );
  }

  Future<void> _openHistoryDetailSheet(
    GoshalaAdoptedHistoryRecord record,
    bool isDark,
  ) async {
    final verified = record.welfareFollowUpStatus
        .toLowerCase()
        .contains('verified') ||
        record.welfareFollowUpStatus.toLowerCase().contains('passed');

    final markVerified = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkBorder : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildAnimalThumbnail(record.photoUrl, record.species, isDark),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.animalName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${record.species} • ${record.breed} • ${record.age}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Brand.darkMuted : const Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cert: ${record.certificateId}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFF0B6B2E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _HistoryInfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Adopted By',
                value: record.adopterName,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _HistoryInfoRow(
                icon: Icons.location_on_outlined,
                label: 'Village / Location',
                value: record.adopterVillage,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _HistoryInfoRow(
                icon: Icons.phone_outlined,
                label: 'Contact',
                value: record.adopterPhone,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _HistoryInfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Adopted Date',
                value: record.adoptedDateLabel,
                isDark: isDark,
              ),
              const SizedBox(height: 8),
              _HistoryInfoRow(
                icon: Icons.verified_user_outlined,
                label: 'Welfare Follow-up',
                value: record.welfareFollowUpStatus,
                isDark: isDark,
              ),
              if (record.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkCard : const Color(0xFFF8FAF8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : const Color(0xFFE5ECE7),
                    ),
                  ),
                  child: Text(
                    record.notes,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (!verified)
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    key: const Key('adoption_verify_followup_btn'),
                    onPressed: () => Navigator.pop(ctx, true),
                    icon: const Icon(Icons.verified_rounded, size: 18),
                    label: const Text(
                      'Mark 30-Day Welfare Check Verified',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0B6B2E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white70 : Brand.forest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (markVerified == true && mounted) {
      await _adoptionRepo.markHistoryFollowUpVerified(record.id);
      if (!mounted) return;
      _showCompactSnackBar(
        'Welfare follow-up verified for ${record.animalName}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final availableAnimals =
        _adoptionRepo.getAvailableAnimals(_animalsController);
    final requests = _adoptionRepo.requests;
    final pendingCount = _adoptionRepo.pendingRequestCount;
    final history = _adoptionRepo.history;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          title: Text(
            'Adoption & Rehoming',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // 3-Segment Pill Tab Bar matching reference image: Available | Requests | History
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Container(
                  key: const Key('goshala_adoption_tabs'),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F2),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark ? Brand.darkBorder : const Color(0xFFE3EAE5),
                    ),
                  ),
                  child: Row(
                    children: [
                      _AdoptionTabPill(
                        label: 'Available',
                        selected: _selectedTabIndex == 0,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                      _AdoptionTabPill(
                        label: 'Requests',
                        badgeCount: pendingCount,
                        selected: _selectedTabIndex == 1,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                      _AdoptionTabPill(
                        label: 'History',
                        selected: _selectedTabIndex == 2,
                        isDark: isDark,
                        onTap: () => setState(() => _selectedTabIndex = 2),
                      ),
                    ],
                  ),
                ),
              ),

              // Active Tab Content
              Expanded(
                child: _selectedTabIndex == 0
                    ? _buildAvailableTab(
                        animals: availableAnimals,
                        isDark: isDark,
                        cardBg: cardBg,
                        border: border,
                        titleColor: titleColor,
                        muted: muted,
                      )
                    : _selectedTabIndex == 1
                        ? _buildRequestsTab(
                            requests: requests,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          )
                        : _buildHistoryTab(
                            history: history,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            titleColor: titleColor,
                            muted: muted,
                          ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _selectedTabIndex == 0
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      key: const Key('adoption_add_for_adoption_btn'),
                      onPressed: () => _openAddForAdoptionSheet(isDark),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B6B2E),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: Brand.forest.withValues(alpha: 0.25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Add for Adoption',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildAvailableTab({
    required List<Animal> animals,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    if (animals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF102A1E)
                      : const Color(0xFFEAFBF0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.volunteer_activism_outlined,
                  size: 36,
                  color: isDark ? const Color(0xFF4ADE80) : const Color(0xFF0B6B2E),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'No Animals Listed for Adoption',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Set any healthy animal’s status to "Adoption Ready" or tap "Add for Adoption" below to display it here.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.4, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
      itemCount: animals.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final animal = animals[idx];
        return Container(
          key: Key('adoption_available_card_${animal.id}'),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildAnimalThumbnail(animal.photoUrl, animal.species, isDark),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        animal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${animal.species} • ${animal.age}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _shortAdoptionSubtitle(animal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: muted.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: isDark
                      ? const Color(0xFF102A1E)
                      : const Color(0xFFE6F9EC),
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('adoption_view_btn_${animal.id}'),
                    onTap: () => _openViewAnimalSheet(animal, isDark),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Text(
                        'View',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFF0B6B2E),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequestsTab({
    required List<GoshalaAdoptionRequest> requests,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    if (requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                size: 40,
                color: muted,
              ),
              const SizedBox(height: 12),
              Text(
                'No Farmer Adoption Requests Yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Incoming adoption applications submitted by farmers will appear here for review.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    // Show Pending requests first so Goshala owner can act quickly
    final ordered = [...requests]..sort((a, b) {
        if (a.isPending && !b.isPending) return -1;
        if (!a.isPending && b.isPending) return 1;
        return 0;
      });

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      itemCount: ordered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final req = ordered[idx];
        final Color statusColor = req.isApproved
            ? const Color(0xFF15803D)
            : (req.isRejected
                ? const Color(0xFFDC2626)
                : const Color(0xFFD97706));
        final Color statusBg = req.isApproved
            ? (isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0))
            : (req.isRejected
                ? (isDark ? const Color(0xFF331619) : const Color(0xFFFEF2F2))
                : (isDark ? const Color(0xFF2D210E) : const Color(0xFFFFF8E6)));

        return Container(
          key: Key('adoption_request_card_${req.id}'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAnimalThumbnail(req.photoUrl, req.species, isDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                req.animalDisplayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: titleColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                req.status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: muted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                req.farmerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${req.farmerVillage} • ${req.requestedAtLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkSurface : const Color(0xFFF8FAF8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          req.isVerifiedFarmer
                              ? Icons.verified_rounded
                              : Icons.agriculture_rounded,
                          size: 14,
                          color: const Color(0xFF15803D),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${req.farmDetails} • ${req.farmerPhone}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      req.reason,
                      style: TextStyle(fontSize: 12.5, height: 1.35, color: muted),
                    ),
                  ],
                ),
              ),
              if (req.isPending) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: Key('adoption_reject_req_${req.id}'),
                        onPressed: () => _rejectFarmerRequest(req),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade600,
                          side: BorderSide(color: Colors.red.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Reject',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        key: Key('adoption_approve_req_${req.id}'),
                        onPressed: () => _approveFarmerRequest(req),
                        icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                        label: const Text(
                          'Approve & Adopt',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0B6B2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab({
    required List<GoshalaAdoptedHistoryRecord> history,
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    final verifiedCount = history
        .where(
          (h) =>
              h.welfareFollowUpStatus.toLowerCase().contains('verified') ||
              h.welfareFollowUpStatus.toLowerCase().contains('passed'),
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      children: [
        // Summary Strip
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF102A1E)
                      : const Color(0xFFEAFBF0),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF166534)
                        : const Color(0xFFBBF7D0),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '${history.length}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFF0B6B2E),
                      ),
                    ),
                    Text(
                      'Total Adopted',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF11223A)
                      : const Color(0xFFEEF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF1D4ED8)
                        : const Color(0xFFBFDBFE),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '$verifiedCount',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF1D4ED8),
                      ),
                    ),
                    Text(
                      'Welfare Verified',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No adopted animals recorded yet.',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
            ),
          )
        else
          ...history.map((record) {
            final isVerified = record.welfareFollowUpStatus
                    .toLowerCase()
                    .contains('verified') ||
                record.welfareFollowUpStatus.toLowerCase().contains('passed');
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                key: Key('adoption_history_card_${record.id}'),
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openHistoryDetailSheet(record, isDark),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAnimalThumbnail(
                          record.photoUrl,
                          record.species,
                          isDark,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      record.animalName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF102A1E)
                                          : const Color(0xFFE6F9EC),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Adopted',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFF4ADE80)
                                            : const Color(0xFF0B6B2E),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${record.species} • ${record.age} • ${record.adoptedDateLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Farmer: ${record.adopterName} (${record.adopterVillage})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    isVerified
                                        ? Icons.verified_rounded
                                        : Icons.schedule_rounded,
                                    size: 13.5,
                                    color: isVerified
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFFD97706),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      record.welfareFollowUpStatus,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isVerified
                                            ? (isDark
                                                ? const Color(0xFF4ADE80)
                                                : const Color(0xFF15803D))
                                            : const Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _AdoptionTabPill extends StatelessWidget {
  const _AdoptionTabPill({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0B6B2E) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? Colors.white
                        : (isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF374151)),
                  ),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryInfoRow extends StatelessWidget {
  const _HistoryInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF0B6B2E),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDark ? Brand.darkMuted : const Color(0xFF4B5563),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }
}

/// Modal Sheet for "Add for Adoption" CTA — lets Goshala owner mark any eligible
/// animal as "Adoption Ready" with an optional adoption description.
class _AddAnimalForAdoptionSheet extends StatefulWidget {
  const _AddAnimalForAdoptionSheet({
    required this.eligibleAnimals,
    required this.isDark,
  });

  final List<Animal> eligibleAnimals;
  final bool isDark;

  @override
  State<_AddAnimalForAdoptionSheet> createState() =>
      _AddAnimalForAdoptionSheetState();
}

class _AddAnimalForAdoptionSheetState extends State<_AddAnimalForAdoptionSheet> {
  late Animal _selectedAnimal;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedAnimal = widget.eligibleAnimals.first;
    _noteCtrl.text = 'Friendly & healthy, vaccinated for adoption';
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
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
                    color: isDark ? Brand.darkBorder : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Animal for Adoption',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a shelter animal to mark as Adoption Ready so verified farmers can apply.',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<Animal>(
                key: const Key('add_adoption_animal_dropdown'),
                initialValue: _selectedAnimal,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select Shelter Animal',
                ),
                items: widget.eligibleAnimals
                    .map(
                      (a) => DropdownMenuItem<Animal>(
                        value: a,
                        child: Text(
                          '${a.name} (${a.species} • ${a.age} • ${a.status})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedAnimal = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('add_adoption_note_field'),
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Adoption Summary / Traits',
                  hintText: 'e.g., Calm & vaccinated, suitable for adoption',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('add_adoption_confirm_btn'),
                  onPressed: () {
                    Navigator.pop(context, {
                      'animal': _selectedAnimal,
                      'note': _noteCtrl.text.trim(),
                    });
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                  label: const Text(
                    'Mark Adoption Ready',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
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

/// Modal Sheet for direct handover of an Adoption Ready animal to a verified farmer.
class _DirectAdoptionHandoverSheet extends StatefulWidget {
  const _DirectAdoptionHandoverSheet({
    required this.animal,
    required this.isDark,
  });

  final Animal animal;
  final bool isDark;

  @override
  State<_DirectAdoptionHandoverSheet> createState() =>
      _DirectAdoptionHandoverSheetState();
}

class _DirectAdoptionHandoverSheetState
    extends State<_DirectAdoptionHandoverSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _villageCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _villageCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty || _villageCtrl.text.trim().isEmpty) {
      setState(() {
        _error = 'Please enter farmer name and village/location.';
      });
      return;
    }
    Navigator.pop(context, {
      'name': _nameCtrl.text.trim(),
      'village': _villageCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim().isEmpty
          ? '+91 98000 00000'
          : _phoneCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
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
                    color: isDark ? Brand.darkBorder : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Record Adoption Handover — ${widget.animal.name}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('handover_farmer_name_field'),
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Adopter Farmer Name *',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('handover_village_field'),
                controller: _villageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Village / District *',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('handover_phone_field'),
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Farmer Phone Number',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Handover & Welfare Notes',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('handover_confirm_btn'),
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Complete Adoption & Save to History',
                    style: TextStyle(fontWeight: FontWeight.w800),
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
