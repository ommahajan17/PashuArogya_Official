import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_adoption_model.dart';
import '../../Model/goshala/goshala_inventory_model.dart';
import '../../Model/goshala/goshala_model.dart';
import '../../Model/goshala/goshala_store_model.dart';
import '../../Model/goshala/goshala_transfer_model.dart';
import '../../Services/backend_goshala_repository.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/goshala_notification_service.dart';
import '../health/health_screen.dart';
import '../notifications/notifications_screen.dart';
import '../vet/find_vet_screen.dart';
import 'goshala_adoption_screen.dart';
import 'goshala_animal_intake_screen.dart';
import 'goshala_community_support_screen.dart';
import 'goshala_daily_care_screen.dart';
import 'goshala_details_screen.dart';
import 'goshala_reports_screen.dart';
import 'goshala_requests_screen.dart';
import 'goshala_supply_store_screen.dart';
import 'goshala_transfer_screen.dart';
import 'goshala_widgets.dart';

class GoshalaScreen extends StatefulWidget {
  const GoshalaScreen({this.state, this.onNavigate, super.key});
  final AppState? state;
  final ValueChanged<int>? onNavigate;

  @override
  State<GoshalaScreen> createState() => _GoshalaScreenState();
}

class _GoshalaScreenState extends State<GoshalaScreen> {
  final TextEditingController _searchController = TextEditingController();
  final AnimalsController _animalsController = AnimalsController();
  String _selectedFilter = 'Near You';
  final List<String> _filters = ['Near You', 'Nearer', 'With Shelter', 'Available'];

  List<Goshala> _allGoshalas = [];
  List<Goshala> _filteredGoshalas = [];
  Map<String, Object?>? _reportsSummary;

  @override
  void initState() {
    super.initState();
    _loadVerifiedGoshalas();
    _animalsController.addListener(_onAnimalsUpdated);
    GoshalaAdoptionRepository.instance.addListener(_onAnimalsUpdated);
    GoshalaTransferRepository.instance.addListener(_onAnimalsUpdated);
    GoshalaInventoryRepository.instance.addListener(_onAnimalsUpdated);
    GoshalaNotificationService.instance.addListener(_onAnimalsUpdated);
    if ((widget.state ?? AppState.instance).role == UserRole.goshala) {
      GoshalaNotificationService.instance.initializeForGoshala();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _animalsController.refreshFromBackend();
          GoshalaInventoryRepository.instance
              .syncFromBackend()
              .catchError((_) {});
          BackendGoshalaRepository()
              .getReportsSummary(period: 'TODAY')
              .then((summary) {
                if (mounted) setState(() => _reportsSummary = summary);
              })
              .catchError((_) {});
        }
      });
    }
  }

  Future<void> _loadVerifiedGoshalas() async {
    try {
      final rows = await BackendGoshalaRepository().getGoshalas();
      final mapped = rows.map((row) {
        final id = row['id']?.toString() ?? '';
        final name = row['name']?.toString() ?? 'Goshala';
        final village = row['village']?.toString().trim() ?? '';
        final district = row['district']?.toString().trim() ?? '';
        final address = row['address']?.toString().trim() ?? '';
        final location = [
          if (village.isNotEmpty) village,
          if (district.isNotEmpty) district,
        ].join(', ');
        final capacity = (row['capacity'] as num?)?.toInt() ?? 0;
        final currentCount =
            (row['current_animal_count'] as num?)?.toInt() ?? 0;
        final available = (capacity - currentCount).clamp(0, capacity);
        return Goshala(
          id: id,
          name: name,
          location: location.isNotEmpty
              ? location
              : (address.isNotEmpty ? address : 'Location unavailable'),
          city: district.isNotEmpty ? district : village,
          distance: '',
          distanceKm: 0,
          rating: 0,
          reviewCount: 0,
          status: available > 0 ? 'Shelter Available' : 'Capacity Full',
          isAvailable: available > 0,
          shelterCapacity: capacity,
          availableSlots: available,
          phone: row['phone']?.toString() ?? '',
          imageUrl: '',
          bannerUrl: '',
          services: const ['Shelter', 'Care'],
          about: address.isNotEmpty
              ? address
              : 'Verified Goshala registered on PashuArogya.',
          facilities: const {},
          photos: const [],
        );
      }).toList(growable: false);
      if (mounted) {
        setState(() => _allGoshalas = mapped);
        _applyFilters();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _allGoshalas = const []);
        _applyFilters();
      }
    }
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onAnimalsUpdated);
    GoshalaAdoptionRepository.instance.removeListener(_onAnimalsUpdated);
    GoshalaTransferRepository.instance.removeListener(_onAnimalsUpdated);
    GoshalaInventoryRepository.instance.removeListener(_onAnimalsUpdated);
    GoshalaNotificationService.instance.removeListener(_onAnimalsUpdated);
    _searchController.dispose();
    super.dispose();
  }

  void _onAnimalsUpdated() {
    if (mounted) setState(() {});
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredGoshalas = _allGoshalas.where((g) {
        final matchesQuery = query.isEmpty ||
            g.name.toLowerCase().contains(query) ||
            g.location.toLowerCase().contains(query) ||
            g.services.any((s) => s.toLowerCase().contains(query));

        if (!matchesQuery) return false;

        if (_selectedFilter == 'Near You') {
          return true;
        } else if (_selectedFilter == 'Nearer') {
          return g.distanceKm <= 10.0;
        } else if (_selectedFilter == 'With Shelter') {
          return g.services.any((s) => s.toLowerCase().contains('shelter'));
        } else if (_selectedFilter == 'Available') {
          return g.isAvailable;
        }
        return true;
      }).toList();
    });
  }

  void _toggleFavorite(String id) {
    setState(() {
      final index = _allGoshalas.indexWhere((g) => g.id == id);
      if (index != -1) {
        _allGoshalas[index].isFavorite = !_allGoshalas[index].isFavorite;
      }
    });
  }

  void _openMoreMenu(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$value selected'),
        backgroundColor: Brand.forest,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGoshalaRole = widget.state?.role == UserRole.goshala;
    final isDark = Brand.isDark(context);

    if (isGoshalaRole) {
      return Scaffold(
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        body: SafeArea(
          bottom: false,
          child: _buildGoshalaManagerView(isDark),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Brand.forest,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          'Find Goshala',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onSelected: _openMoreMenu,
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'Register New Goshala', child: Text('Register Goshala')),
              PopupMenuItem(value: 'My Shelter Requests', child: Text('My Shelter Requests')),
              PopupMenuItem(value: 'Helpline & Support', child: Text('Helpline & FAQ')),
            ],
          ),
        ],
      ),
      body: _buildFarmerDiscoveryView(isDark),
    );
  }

  // SCREEN 1: Find Goshala (Farmer Discovery View)
  Widget _buildFarmerDiscoveryView(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
      children: [
        // Search Bar
        Container(
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? Brand.darkBorder : Brand.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => _applyFilters(),
            style: TextStyle(
              color: isDark ? Colors.white : Brand.forest,
            ),
            decoration: InputDecoration(
              hintText: 'Search by location, name or services',
              hintStyle: TextStyle(
                fontSize: 13,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark ? Brand.darkMuted : Brand.muted,
                size: 22,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: isDark ? Colors.white : null,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        _applyFilters();
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Filter Pills Row
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = _filters[index];
              final isSelected = _selectedFilter == filter;

              return InkWell(
                onTap: () {
                  setState(() => _selectedFilter = filter);
                  _applyFilters();
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                        : (isDark ? Brand.darkCard : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                          : (isDark ? Brand.darkBorder : Brand.border),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    filter,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Brand.darkMuted : Brand.forest),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Goshala Cards List
        if (_filteredGoshalas.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: isDark ? Brand.darkMuted : Brand.muted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No goshalas found matching criteria.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Brand.forest,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedFilter = 'Near You');
                      _applyFilters();
                    },
                    child: const Text('Reset Search & Filters'),
                  ),
                ],
              ),
            ),
          )
        else
          ..._filteredGoshalas.map((goshala) {
            final isLimited = goshala.status.toLowerCase().contains('limited');

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? Brand.darkBorder : Brand.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GoshalaDetailsScreen(goshala: goshala),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Photo
                      GoshalaThumbnail(
                        imageUrl: goshala.imageUrl,
                        width: 78,
                        height: 78,
                        borderRadius: 14,
                      ),
                      const SizedBox(width: 12),

                      // Information
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title & Favorite Heart
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    goshala.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => _toggleFavorite(goshala.id),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Icon(
                                      goshala.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 20,
                                      color: goshala.isFavorite ? Colors.redAccent : Colors.redAccent.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),

                            // Location & Distance (e.g. Pune, 2 km)
                            Text(
                              '${goshala.city}, ${goshala.distance}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Rating & Reviews (e.g. ★ 4.8 (120))
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                                const SizedBox(width: 3),
                                Text(
                                  goshala.rating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : Brand.forest,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '(${goshala.reviewCount})',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark ? Brand.darkMuted : Brand.muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isLimited
                                          ? (isDark ? const Color(0xFF451A1A) : const Color(0xFFFEF2F2))
                                          : (isDark ? Brand.darkPale : const Color(0xFFE8F5E9)),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isLimited
                                            ? (isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFCA5A5))
                                            : (isDark ? const Color(0xFF166534) : const Color(0xFFA7F3D0)),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isLimited ? Icons.info_outline_rounded : Icons.check_circle_rounded,
                                          size: 13,
                                          color: isLimited ? const Color(0xFFDC2626) : (isDark ? const Color(0xFF86EFAC) : Brand.green),
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            goshala.status,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: isLimited ? const Color(0xFFDC2626) : (isDark ? const Color(0xFF86EFAC) : Brand.green),
                                            ),
                                          ),
                                        ),
                                      ],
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
            );
          }),
      ],
    );
  }

  Future<void> _openQuickAddAnimalSheet(bool isDark) async {
    final addedAnimal = await Navigator.push<Animal>(
      context,
      MaterialPageRoute(
        builder: (_) => const GoshalaAnimalIntakeScreen(),
      ),
    );
    if (addedAnimal != null && mounted) {
      _animalsController.add(addedAnimal);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${addedAnimal.name} added to Goshala shelter herd',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: Brand.forest,
          duration: const Duration(seconds: 5),
          persist: false,
          behavior: SnackBarBehavior.floating,
          elevation: 3,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.fromLTRB(14, 2, 6, 2),
          actionOverflowThreshold: 0.65,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'View Animals',
            textColor: const Color(0xFF86EFAC),
            onPressed: () => widget.onNavigate?.call(1),
          ),
        ),
      );
    }
  }

  void _openVetVisitDetailsSheet(bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medical_information_rounded,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scheduled Veterinary Visit',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Brand.forest,
                          ),
                        ),
                        Text(
                          'Today • 4:00 PM at Shelter Isolation Ward',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Brand.darkMuted : Brand.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'No scheduled veterinarian visit is on file yet. Open Care to review active shelter health tasks.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        widget.onNavigate?.call(2);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Brand.green,
                        side: const BorderSide(color: Brand.green),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Open Care Tab',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FindVetScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Contact Vet',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openUpdateStockSheet(bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _UpdateGoshalaStockSheet(isDark: isDark),
    );
  }

  void _openFilteredRequests(AppState activeState, String filter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoshalaRequestsScreen(
          state: activeState,
          onNavigate: widget.onNavigate,
          initialFilter: filter,
          showBackButton: true,
        ),
      ),
    );
  }

  // Goshala Home Page matching reference UI (Header, Sanctuary Banner, 4 Tinted KPI Cards,
  // 8 Quick Action Grid, Today's Overview, plus Goshala Owner Capacity/Fodder & Rescue Essentials)
  Widget _buildGoshalaManagerView(bool isDark) {
    final activeState = widget.state ?? AppState.instance;
    final shelterName = activeState.resolvedUserName;
    final locationParts = [
      if (activeState.village != null && activeState.village!.trim().isNotEmpty)
        activeState.village!.trim(),
      if (activeState.district != null && activeState.district!.trim().isNotEmpty)
        activeState.district!.trim(),
    ];
    final locationText = locationParts.isNotEmpty
        ? locationParts.join(', ')
        : 'Wagholi, Pune';

    final animals = _animalsController.animals;
    final totalAnimals = animals.length;
    final attentionAnimals = animals.where((a) {
      final s = a.status.toLowerCase();
      return s.contains('treatment') ||
          s.contains('attention') ||
          s.contains('sick');
    }).length;
    final underTreatment = attentionAnimals;
    final parsedCap = int.tryParse(
          RegExp(r'\d+').firstMatch(activeState.livestockCount ?? '')?.group(0) ??
              '',
        ) ??
        GoshalaInventoryRepository.instance.shelterCapacity;
    final shelterCapacity =
        parsedCap > totalAnimals ? parsedCap : GoshalaInventoryRepository.instance.shelterCapacity;

    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // 1. Top Goshala Header (Circular Avatar + Real Shelter Name & Location + Green Notification Bell)
        Row(
          children: [
            InkWell(
              onTap: () => widget.onNavigate?.call(4),
              borderRadius: BorderRadius.circular(26),
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Brand.green.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/onboarding_preventive_care.png',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.15),
                    errorBuilder: (_, _, _) => Container(
                      color: Brand.green.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.home_work_rounded,
                        color: Brand.green,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => widget.onNavigate?.call(4),
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shelterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      locationText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('goshala_home_notif_bell'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationsScreen(appState: widget.state),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  child: Builder(
                    builder: (_) {
                      final unread =
                          GoshalaNotificationService.instance.unreadCount;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.notifications_rounded,
                            size: 28,
                            color: isDark
                                ? const Color(0xFF4ADE80)
                                : Brand.forest,
                          ),
                          if (unread > 0)
                            Positioned(
                              right: -4,
                              top: -3,
                              child: Container(
                                key: const Key('goshala_home_notif_badge'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        isDark ? Brand.darkBg : Brand.cream,
                                    width: 1.4,
                                  ),
                                ),
                                child: Text(
                                  unread > 9 ? '9+' : '$unread',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 2. Illustrated Goshala Sanctuary Hero Banner
        Container(
          key: const Key('goshala_home_hero_banner'),
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/onboarding_preventive_care.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.08),
                errorBuilder: (_, _, _) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Brand.forest, Brand.green],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Brand.forest.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: Color(0xFF86EFAC),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Verified Sanctuary',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3. 4-Column Color-Tinted KPI Stat Cards (Total Animals, New Intake, Under Treatment, Adoption Ready)
        Row(
          children: [
            Expanded(
              child: _TintedStatTile(
                value: '$totalAnimals',
                label: 'Total Animals',
                bgColor: isDark ? const Color(0xFF102A1E) : const Color(0xFFEAFBF0),
                borderColor: isDark
                    ? const Color(0xFF166534)
                    : const Color(0xFFBBF7D0),
                accentColor: isDark
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFF15803D),
                onTap: () => widget.onNavigate?.call(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TintedStatTile(
                value:
                    '${GoshalaTransferRepository.instance.completedIncomingAnimalCount}',
                label: 'New Intake',
                bgColor: isDark ? const Color(0xFF11223A) : const Color(0xFFEEF6FF),
                borderColor: isDark
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFFBFDBFE),
                accentColor: isDark
                    ? const Color(0xFF60A5FA)
                    : const Color(0xFF1D4ED8),
                onTap: () => _openFilteredRequests(activeState, 'Shelter'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TintedStatTile(
                value: '$underTreatment',
                label: 'Under Treatment',
                bgColor: isDark ? const Color(0xFF2D210E) : const Color(0xFFFFF8E6),
                borderColor: isDark
                    ? const Color(0xFFB45309)
                    : const Color(0xFFFDE68A),
                accentColor: isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFD97706),
                onTap: () => widget.onNavigate?.call(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TintedStatTile(
                value:
                    '${GoshalaAdoptionRepository.instance.getAvailableAnimals(_animalsController).length}',
                label: 'Adoption Ready',
                bgColor: isDark ? const Color(0xFF331619) : const Color(0xFFFFF0F0),
                borderColor: isDark
                    ? const Color(0xFF991B1B)
                    : const Color(0xFFFECACA),
                accentColor: isDark
                    ? const Color(0xFFF87171)
                    : const Color(0xFFDC2626),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GoshalaAdoptionScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 4. 3x2 Quick Action Grid (3 buttons per horizontal row)
        Row(
          key: const Key('goshala_quick_actions_row_1'),
          children: [
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.add_box_outlined,
                label: 'Add Animal',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () => _openQuickAddAnimalSheet(isDark),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.health_and_safety_outlined,
                label: 'Health Check',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HealthScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.medical_services_outlined,
                label: 'Treatment',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () => widget.onNavigate?.call(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          key: const Key('goshala_quick_actions_row_2'),
          children: [
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.assignment_outlined,
                label: 'Requests',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () => widget.onNavigate?.call(3),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.groups_outlined,
                label: 'Community',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GoshalaCommunitySupportScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                icon: Icons.assessment_outlined,
                label: 'Reports',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GoshalaReportsScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),
        // Row 3: Daily Care, Adoption & Transfer Quick Actions
        Row(
          key: const Key('goshala_quick_actions_row_3'),
          children: [
            Expanded(
              child: _GoshalaGridActionTile(
                key: const Key('goshala_quick_action_daily_care'),
                icon: Icons.fact_check_outlined,
                label: 'Daily Care',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GoshalaDailyCareHubScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                key: const Key('goshala_quick_action_adoption'),
                icon: Icons.volunteer_activism_outlined,
                label: 'Adoption',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GoshalaAdoptionScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GoshalaGridActionTile(
                key: const Key('goshala_quick_action_transfer'),
                icon: Icons.swap_horiz_rounded,
                label: 'Transfer',
                cardBg: cardBg,
                border: border,
                iconColor: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                textColor: titleColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          GoshalaTransferScreen(state: activeState),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 5. Shelter Capacity, Food Stock & Medicine Stock Card (above Today's Overview)
        Builder(
          builder: (_) {
            final inv = GoshalaInventoryRepository.instance;
            final maxShelter = inv.shelterCapacity > totalAnimals
                ? inv.shelterCapacity
                : (shelterCapacity > totalAnimals ? shelterCapacity : totalAnimals + 10);
            final availableShelterPct =
                (((maxShelter - totalAnimals) / maxShelter) * 100)
                    .clamp(0.0, 100.0);

            return Container(
              key: const Key('goshala_shelter_capacity_card'),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warehouse_outlined,
                        size: 18,
                        color: isDark ? const Color(0xFF4ADE80) : Brand.forest,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Shelter Capacity & Stock',
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                      ),
                      InkWell(
                        key: const Key('goshala_update_stock_btn'),
                        onTap: () => _openUpdateStockSheet(isDark),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF102A1E)
                                : const Color(0xFFEAFBF0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Update',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF4ADE80)
                                  : Brand.forest,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Shelter Capacity Meter (matching Food Capacity UI)
                  _StockProgressMeter(
                    key: const Key('goshala_shelter_space_section'),
                    barKey: const Key('goshala_shelter_space_bar'),
                    icon: Icons.home_work_outlined,
                    title: 'Shelter Capacity',
                    quantityLabel: '$totalAnimals / $maxShelter animals',
                    percent: availableShelterPct,
                    availablePrefix: 'Space Available',
                    customStatusLabel: availableShelterPct > 60
                        ? 'Open Space'
                        : (availableShelterPct >= 30
                            ? 'Filling Up'
                            : 'Near Full'),
                    isDark: isDark,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                  ),
                  const SizedBox(height: 10),

                  // Food Capacity & Available Food % (Green >60%, Yellow 30-60%, Red <30%)
                  _StockProgressMeter(
                    key: const Key('goshala_food_stock_section'),
                    barKey: const Key('goshala_food_stock_bar'),
                    icon: Icons.grass_rounded,
                    title: 'Food Capacity',
                    quantityLabel:
                        '${inv.foodAvailableKg} / ${inv.foodCapacityKg} kg',
                    percent: inv.foodPercent,
                    isDark: isDark,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                  ),
                  const SizedBox(height: 10),

                  // Medicine Stock Capacity & Available Medicine % (Green >60%, Yellow 30-60%, Red <30%)
                  _StockProgressMeter(
                    key: const Key('goshala_medicine_stock_section'),
                    barKey: const Key('goshala_medicine_stock_bar'),
                    icon: Icons.medication_outlined,
                    title: 'Medicine Stock',
                    quantityLabel:
                        '${inv.medicineAvailableUnits} / ${inv.medicineCapacityUnits} units',
                    percent: inv.medicinePercent,
                    isDark: isDark,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                  ),

                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('goshala_restock_food_btn'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GoshalaSupplyStoreScreen(
                                  mode: GoshalaStoreMode.food,
                                  state: activeState,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.eco_outlined, size: 16),
                          label: const Text(
                            'Restock Food',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0B6B2E),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 8,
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
                          key: const Key('goshala_order_medicines_btn'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GoshalaSupplyStoreScreen(
                                  mode: GoshalaStoreMode.medicines,
                                  state: activeState,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.local_pharmacy_outlined,
                            size: 16,
                          ),
                          label: const Text(
                            'Order Medicines',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.forest,
                            side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF166534)
                                  : Brand.green,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 8,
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
            );
          },
        ),

        const SizedBox(height: 14),

        // 6. Today's Overview Card
        Material(
          key: const Key('goshala_todays_overview_card'),
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Overview",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (_) {
                    final newReq =
                        (_reportsSummary?['pendingIntakeRequests'] as num?)
                            ?.toInt() ??
                        0;
                    final consults =
                        (_reportsSummary?['upcomingConsultations'] as num?)
                            ?.toInt() ??
                        0;
                    final followUps =
                        (_reportsSummary?['followUpsDue'] as num?)?.toInt() ??
                        0;
                    final adoptions = GoshalaAdoptionRepository
                        .instance
                        .pendingRequestCount;
                    return Column(
                      children: [
                        _OverviewRow(
                          badgeBg: isDark
                              ? const Color(0xFF3F1A1D)
                              : const Color(0xFFFEE2E2),
                          badgeChild: const Icon(
                            Icons.notification_important_rounded,
                            size: 18,
                            color: Color(0xFFEF4444),
                          ),
                          title: '$newReq Pending Intake Requests',
                          textColor: titleColor,
                          muted: muted,
                          onTap: () => widget.onNavigate?.call(3),
                        ),
                        _OverviewRow(
                          badgeBg: isDark
                              ? const Color(0xFF332610)
                              : const Color(0xFFFEF3C7),
                          badgeChild: const Icon(
                            Icons.medical_information_rounded,
                            size: 18,
                            color: Color(0xFFD97706),
                          ),
                          title: '$consults Active Vet Consultations',
                          textColor: titleColor,
                          muted: muted,
                          onTap: () => _openVetVisitDetailsSheet(isDark),
                        ),
                        _OverviewRow(
                          badgeBg: isDark
                              ? const Color(0xFF152847)
                              : const Color(0xFFDBEAFE),
                          badgeChild: Text(
                            '$followUps',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          title: '$followUps Follow-ups Due',
                          textColor: titleColor,
                          muted: muted,
                          onTap: () => widget.onNavigate?.call(2),
                        ),
                        _OverviewRow(
                          badgeBg: isDark
                              ? const Color(0xFF36210E)
                              : const Color(0xFFFFEDD5),
                          badgeChild: Text(
                            '$adoptions',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFEA580C),
                            ),
                          ),
                          title: '$adoptions Adoption Inquiries',
                          textColor: titleColor,
                          muted: muted,
                          showDivider: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GoshalaAdoptionScreen(
                                  state: activeState,
                                  initialTabIndex: 1,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TintedStatTile extends StatelessWidget {
  const _TintedStatTile({
    required this.value,
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.accentColor,
    required this.onTap,
  });

  final String value;
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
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

class _GoshalaGridActionTile extends StatelessWidget {
  const _GoshalaGridActionTile({
    required this.icon,
    required this.label,
    required this.cardBg,
    required this.border,
    required this.iconColor,
    required this.textColor,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final Color cardBg;
  final Color border;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: iconColor),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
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

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({
    required this.badgeBg,
    required this.badgeChild,
    required this.title,
    required this.textColor,
    required this.muted,
    required this.onTap,
    this.showDivider = true,
  });

  final Color badgeBg;
  final Widget badgeChild;
  final String title;
  final Color textColor;
  final Color muted;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    shape: BoxShape.circle,
                  ),
                  child: badgeChild,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: muted),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: muted.withValues(alpha: 0.14),
          ),
      ],
    );
  }
}

class _StockProgressMeter extends StatelessWidget {
  const _StockProgressMeter({
    required this.barKey,
    required this.icon,
    required this.title,
    required this.quantityLabel,
    required this.percent,
    required this.isDark,
    required this.border,
    required this.titleColor,
    required this.muted,
    this.availablePrefix = 'Available',
    this.customStatusLabel,
    super.key,
  });

  final Key barKey;
  final IconData icon;
  final String title;
  final String quantityLabel;
  final double percent;
  final bool isDark;
  final Color border;
  final Color titleColor;
  final Color muted;
  final String availablePrefix;
  final String? customStatusLabel;

  @override
  Widget build(BuildContext context) {
    final barColor = GoshalaInventoryRepository.colorForPercentage(percent);
    final labelColor = GoshalaInventoryRepository.textColorForPercentage(
      percent,
      isDark: isDark,
    );
    final statusText = customStatusLabel ??
        GoshalaInventoryRepository.statusLabelForPercentage(percent);
    final pctInt = percent.round();

    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: BoxDecoration(
        color: barColor.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: barColor.withValues(alpha: isDark ? 0.35 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: labelColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$title • $quantityLabel',
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: isDark ? 0.24 : 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$pctInt%',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: labelColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              key: barKey,
              value: (percent / 100.0).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: border,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$availablePrefix: $pctInt%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: labelColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpdateGoshalaStockSheet extends StatefulWidget {
  const _UpdateGoshalaStockSheet({required this.isDark});
  final bool isDark;

  @override
  State<_UpdateGoshalaStockSheet> createState() =>
      _UpdateGoshalaStockSheetState();
}

class _UpdateGoshalaStockSheetState extends State<_UpdateGoshalaStockSheet> {
  final _inv = GoshalaInventoryRepository.instance;
  late final TextEditingController _shelterCapCtrl;
  late final TextEditingController _foodAvailCtrl;
  late final TextEditingController _foodCapCtrl;
  late final TextEditingController _medAvailCtrl;
  late final TextEditingController _medCapCtrl;

  @override
  void initState() {
    super.initState();
    _shelterCapCtrl = TextEditingController(text: '${_inv.shelterCapacity}');
    _foodAvailCtrl = TextEditingController(text: '${_inv.foodAvailableKg}');
    _foodCapCtrl = TextEditingController(text: '${_inv.foodCapacityKg}');
    _medAvailCtrl =
        TextEditingController(text: '${_inv.medicineAvailableUnits}');
    _medCapCtrl = TextEditingController(text: '${_inv.medicineCapacityUnits}');
  }

  @override
  void dispose() {
    _shelterCapCtrl.dispose();
    _foodAvailCtrl.dispose();
    _foodCapCtrl.dispose();
    _medAvailCtrl.dispose();
    _medCapCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final sCap = int.tryParse(_shelterCapCtrl.text.trim());
    final fAvail = int.tryParse(_foodAvailCtrl.text.trim());
    final fCap = int.tryParse(_foodCapCtrl.text.trim());
    final mAvail = int.tryParse(_medAvailCtrl.text.trim());
    final mCap = int.tryParse(_medCapCtrl.text.trim());

    if (sCap == null ||
        sCap < 1 ||
        fAvail == null ||
        fAvail < 0 ||
        fCap == null ||
        fCap < 1 ||
        mAvail == null ||
        mAvail < 0 ||
        mCap == null ||
        mCap < 1 ||
        fAvail > fCap ||
        mAvail > mCap) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid numbers. Available stock cannot exceed capacity.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    try {
      await _inv.saveToBackend(
        foodAvailableKg: fAvail,
        foodCapacityKg: fCap,
        medicineAvailableUnits: mAvail,
        medicineCapacityUnits: mCap,
      );
      await BackendIdentityRepository().saveGoshalaProfile(
        name: AppState.instance.resolvedUserName,
        capacity: sCap,
      );
      await _inv.updateShelterCapacity(sCap);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save inventory: $error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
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
              const SizedBox(height: 14),
              Text(
                'Update Capacity & Stock',
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bar color automatically updates: Green (>60%), Yellow (30–60%), Red (<30%).',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('stock_shelter_cap_field'),
                controller: _shelterCapCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Shelter Capacity (Max Animals)',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('stock_food_avail_field'),
                      controller: _foodAvailCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Available Food (kg)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('stock_food_cap_field'),
                      controller: _foodCapCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Food Capacity (kg)',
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
                      key: const Key('stock_med_avail_field'),
                      controller: _medAvailCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Available Medicine',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('stock_med_cap_field'),
                      controller: _medCapCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Medicine Capacity',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('stock_save_btn'),
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Save Stock Levels',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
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
