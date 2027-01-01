import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_veterinary_repository.dart';
import '../animals/animal_profile_screen.dart';
import '../vet/consultation_screen.dart';
import '../vet/vet_chat_screen.dart';

/// Step 1 of Goshala Veterinary Consultation:
/// Lists all registered veterinary doctors with important shelter filters
/// (All, Nearest, Available Now, Top Rated, Emergency 24x7) and live search.
/// Selecting a doctor opens [GoshalaVetConsultationProfileScreen] (Image 4 UI).
class GoshalaVetDirectoryScreen extends StatefulWidget {
  const GoshalaVetDirectoryScreen({
    required this.animal,
    this.caseSummary,
    super.key,
  });

  final Animal animal;
  final String? caseSummary;

  @override
  State<GoshalaVetDirectoryScreen> createState() =>
      _GoshalaVetDirectoryScreenState();
}

class _GoshalaVetDirectoryScreenState extends State<GoshalaVetDirectoryScreen> {
  static const List<String> _filters = [
    'All',
    'Nearest',
    'Available Now',
    'Top Rated',
    'Emergency 24x7',
  ];

  final TextEditingController _searchController = TextEditingController();
  final _vetRepo = BackendVeterinaryRepository();
  final _identityRepo = BackendIdentityRepository();
  String _selectedFilter = 'All';
  List<VetDoctor> _backendDoctors = const [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadNearbyDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNearbyDoctors() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      double? lat;
      double? lng;
      try {
        final profile = await _identityRepo.getCurrentProfile();
        final plat = profile?['latitude'];
        final plng = profile?['longitude'];
        if (plat is num && plng is num) {
          lat = plat.toDouble();
          lng = plng.toDouble();
        }
      } catch (_) {}
      if (lat == null || lng == null) {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse ||
            perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 6),
            ),
          );
          lat = pos.latitude;
          lng = pos.longitude;
        }
      }
      if (lat == null || lng == null) {
        if (!mounted) return;
        setState(() {
          _backendDoctors = const [];
          _loadError =
              'Enable location or save your Goshala coordinates to find nearby verified veterinarians.';
          _isLoading = false;
        });
        return;
      }
      final rows = await _vetRepo.findNearby(
        latitude: lat,
        longitude: lng,
        radiusMeters: 50000,
      );
      if (!mounted) return;
      setState(() {
        _backendDoctors = rows.map(VetDoctor.fromBackend).toList();
        _isLoading = false;
      });
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load nearby veterinarians.';
        _isLoading = false;
      });
    }
  }

  List<VetDoctor> _filteredDoctors() {
    final query = _searchController.text.trim().toLowerCase();
    final list = List<VetDoctor>.from(_backendDoctors);

    var filtered = list.where((doc) {
      final matchesQuery = query.isEmpty ||
          doc.name.toLowerCase().contains(query) ||
          doc.qualification.toLowerCase().contains(query) ||
          doc.specialization.toLowerCase().contains(query) ||
          doc.clinic.name.toLowerCase().contains(query) ||
          doc.clinic.address.toLowerCase().contains(query) ||
          doc.tags.any((t) => t.toLowerCase().contains(query));

      if (!matchesQuery) return false;

      switch (_selectedFilter) {
        case 'Nearest':
          return doc.distanceKm <= 6.0;
        case 'Available Now':
          return doc.isAvailable;
        case 'Emergency 24x7':
          return doc.clinic.emergencyAvailable;
        default:
          return true;
      }
    }).toList();

    if (_selectedFilter == 'Nearest') {
      filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (_selectedFilter == 'Top Rated') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    return filtered;
  }

  Future<void> _openDoctorConsultation(VetDoctor doctor) async {
    final bookedSummary = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaVetConsultationProfileScreen(
          doctor: doctor,
          animal: widget.animal,
          caseSummary: widget.caseSummary,
        ),
      ),
    );
    if (bookedSummary != null && mounted) {
      Navigator.pop(context, bookedSummary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    final doctors = _filteredDoctors();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Veterinary Doctors',
              style: TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w900,
                color: titleColor,
              ),
            ),
            Text(
              'For ${widget.animal.name} (${widget.animal.species})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              key: const Key('goshala_vet_search_field'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search doctor, clinic, specialization...',
                hintStyle: TextStyle(fontSize: 13, color: muted),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded, size: 18),
                      )
                    : null,
                filled: true,
                fillColor: cardBg,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: border),
                ),
              ),
            ),
          ),

          // Filter Chips (All, Nearest, Available Now, Top Rated, Emergency 24x7)
          SizedBox(
            key: const Key('goshala_vet_filter_bar'),
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final f = _filters[idx];
                final selected = _selectedFilter == f;
                return Material(
                  color: selected
                      ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                      : cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: selected ? Brand.forest : border,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => setState(() => _selectedFilter = f),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (f == 'Nearest') ...[
                            Icon(
                              Icons.near_me_rounded,
                              size: 14,
                              color: selected ? Colors.white : Brand.green,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            f,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w800 : FontWeight.w600,
                              color: selected ? Colors.white : titleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Doctor List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Brand.green),
                  )
                : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _loadNearbyDoctors,
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Brand.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : doctors.isEmpty
                ? Center(
                    child: Text(
                      'No verified veterinary doctors found nearby.',
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: doctors.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) {
                      final doc = doctors[idx];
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
                          onTap: () => _openDoctorConsultation(doc),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _DoctorPortraitAvatar(
                                      doctor: doc,
                                      size: 56,
                                      isDark: isDark,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  doc.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w900,
                                                    color: titleColor,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: doc.isAvailable
                                                      ? Brand.green
                                                          .withValues(
                                                              alpha: 0.14)
                                                      : Colors.orange
                                                          .withValues(
                                                              alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  doc.isAvailable
                                                      ? 'Available'
                                                      : 'Busy',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: doc.isAvailable
                                                        ? (isDark
                                                            ? const Color(
                                                                0xFF86EFAC)
                                                            : Brand.green)
                                                        : const Color(
                                                            0xFFD97706),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${doc.qualification} • ${doc.experienceYears} yrs exp',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? const Color(0xFF86EFAC)
                                                  : Brand.green,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            doc.specialization,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: muted,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '${doc.distanceKm.toStringAsFixed(1)} km',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 15,
                                      color: Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        '${doc.rating.toStringAsFixed(1)} (${doc.reviewCount})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Profile',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? const Color(0xFF86EFAC)
                                                : Brand.green,
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: isDark
                                              ? const Color(0xFF86EFAC)
                                              : Brand.green,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Step 2 of Goshala Veterinary Consultation matching Image 4:
/// Centered "Vet Consultation" header, Doctor Profile Card (Avatar, Name,
/// Qualification, Consultation Slot, VCI Reg & Clinic details), 3 horizontal
/// tiles (Chat, Audio Call, Video Call), Animal Case Card ("Case: Gauri (Cow)"),
/// full Vet Clinic & Specialties info, and full-width "Start Consultation" CTA.
class GoshalaVetConsultationProfileScreen extends StatefulWidget {
  const GoshalaVetConsultationProfileScreen({
    required this.doctor,
    required this.animal,
    this.caseSummary,
    super.key,
  });

  final VetDoctor doctor;
  final Animal animal;
  final String? caseSummary;

  @override
  State<GoshalaVetConsultationProfileScreen> createState() =>
      _GoshalaVetConsultationProfileScreenState();
}

class _GoshalaVetConsultationProfileScreenState
    extends State<GoshalaVetConsultationProfileScreen> {
  static const List<String> _slots = [
    'Today, 11:00 AM',
    'Today, 2:30 PM',
    'Today, 5:00 PM',
    'Tomorrow, 10:00 AM',
  ];

  String _selectedSlot = _slots.first;

  String get _effectiveCaseSubtitle {
    if (widget.caseSummary != null && widget.caseSummary!.trim().isNotEmpty) {
      return widget.caseSummary!.trim();
    }
    final statusLower = widget.animal.status.toLowerCase();
    if (statusLower.contains('treatment') || statusLower.contains('attention')) {
      return 'Skin Lesions • Review Treatment';
    }
    if (statusLower.contains('recover')) {
      return 'Recovery Follow-up • Diet & Dressing';
    }
    return '${widget.animal.status} • Routine Veterinary Review';
  }

  void _openSlotPicker(bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Consultation Slot',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 10),
              ..._slots.map((slot) {
                final selected = slot == _selectedSlot;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: Brand.green,
                  ),
                  title: Text(
                    slot,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    setState(() => _selectedSlot = slot);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _recordConsultationActivity(String mode) {
    final now = DateTime.now();
    final today = '${now.day}/${now.month}/${now.year}';
    AnimalsController().addActivity(
      widget.animal.id,
      AnimalActivity(
        title: 'Vet Consultation ($mode) — ${widget.doctor.name} ($_selectedSlot)',
        date: today,
        status: 'Scheduled',
        type: ActivityType.vetRecord,
      ),
    );
  }

  void _openChat() {
    _recordConsultationActivity('Chat');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VetChatScreen(
          doctor: widget.doctor,
          isDoctorView: false,
        ),
      ),
    );
  }

  void _openCallConsultation(String mode) {
    _recordConsultationActivity(mode);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConsultationScreen(
          doctorName: widget.doctor.name,
          animalName: widget.animal.name,
          animalId: widget.animal.id,
          initialTab: 0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);
    final doc = widget.doctor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        title: Text(
          'Vet Consultation',
          style: TextStyle(
            fontSize: 19.5,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: [
                  // 1. Doctor Profile Header Card (Exact Match to Image 4)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.2 : 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _DoctorPortraitAvatar(
                              doctor: doc,
                              size: 74,
                              isDark: isDark,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${doc.qualification}.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: muted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () => _openSlotPicker(isDark),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Consultation: $_selectedSlot',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? const Color(0xFF86EFAC)
                                                  : Brand.forest,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 16,
                                          color: isDark
                                              ? const Color(0xFF86EFAC)
                                              : Brand.green,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: border),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _miniStat(
                              icon: Icons.verified_user_outlined,
                              label: doc.registrationNumber,
                              muted: muted,
                            ),
                            const SizedBox(width: 10),
                            _miniStat(
                              icon: Icons.near_me_outlined,
                              label: '${doc.distanceKm.toStringAsFixed(1)} km',
                              muted: muted,
                            ),
                            const SizedBox(width: 10),
                            _miniStat(
                              icon: Icons.star_rounded,
                              label: '${doc.rating.toStringAsFixed(1)} ★',
                              muted: muted,
                              iconColor: const Color(0xFFF59E0B),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Three Horizontal Communication Tiles (Chat, Audio Call, Video Call)
                  Row(
                    children: [
                      Expanded(
                        child: _CommActionTile(
                          key: const Key('vet_consult_chat_tile'),
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Chat',
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          isDark: isDark,
                          onTap: _openChat,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CommActionTile(
                          key: const Key('vet_consult_audio_tile'),
                          icon: Icons.call_rounded,
                          label: 'Audio Call',
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          isDark: isDark,
                          onTap: () => _openCallConsultation('Audio Call'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CommActionTile(
                          key: const Key('vet_consult_video_tile'),
                          icon: Icons.videocam_rounded,
                          label: 'Video Call',
                          cardBg: cardBg,
                          border: border,
                          titleColor: titleColor,
                          isDark: isDark,
                          onTap: () => _openCallConsultation('Video Call'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 3. Active Animal Case Card (Exact Match to Image 4)
                  Material(
                    color: cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AnimalProfileScreen(
                              animal: widget.animal,
                              isGoshalaView: true,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Case: ${widget.animal.name} (${widget.animal.species})',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _effectiveCaseSubtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. Essential Doctor & Clinic Information Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Doctor & Clinic Details',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _detailRow(
                          Icons.local_hospital_outlined,
                          doc.clinic.name,
                          titleColor,
                          muted,
                        ),
                        const SizedBox(height: 6),
                        _detailRow(
                          Icons.location_on_outlined,
                          '${doc.clinic.address} (${doc.clinic.travelEstimate})',
                          muted,
                          muted,
                        ),
                        const SizedBox(height: 6),
                        _detailRow(
                          Icons.schedule_rounded,
                          doc.clinic.timings,
                          muted,
                          muted,
                        ),
                        const SizedBox(height: 6),
                        _detailRow(
                          Icons.call_outlined,
                          'Contact: ${doc.phone} • ${doc.experienceYears} yrs clinical experience',
                          muted,
                          muted,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: doc.tags
                              .map(
                                (tag) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Brand.green.withValues(alpha: 0.11),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : Brand.forest,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Full-Width Bottom "Start Consultation" Button (Exact Match to Image 4)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  key: const Key('vet_start_consultation_btn'),
                  onPressed: () {
                    _recordConsultationActivity('Live Consultation');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConsultationScreen(
                          doctorName: doc.name,
                          animalName: widget.animal.name,
                          animalId: widget.animal.id,
                          initialTab: 0,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: Brand.forest.withValues(alpha: 0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Start Consultation',
                    style: TextStyle(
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
    );
  }

  Widget _miniStat({
    required IconData icon,
    required String label,
    required Color muted,
    Color? iconColor,
  }) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor ?? Brand.green),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String text,
    Color textColor,
    Color iconColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _DoctorPortraitAvatar extends StatelessWidget {
  const _DoctorPortraitAvatar({
    required this.doctor,
    required this.size,
    required this.isDark,
  });

  final VetDoctor doctor;
  final double size;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF143528), Color(0xFF1E4E3B)]
              : const [Color(0xFFE6F4EA), Color(0xFFCDEBD7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Brand.green.withValues(alpha: 0.35),
          width: 2,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.person_rounded,
            size: size * 0.56,
            color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: const Color(0xFF15803D),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? Brand.darkCard : Colors.white,
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.medical_services_rounded,
                size: size * 0.15,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommActionTile extends StatelessWidget {
  const _CommActionTile({
    required this.icon,
    required this.label,
    required this.cardBg,
    required this.border,
    required this.titleColor,
    required this.isDark,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color cardBg;
  final Color border;
  final Color titleColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF102A1E)
                      : const Color(0xFFDDF7E5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isDark
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFF15803D),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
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
