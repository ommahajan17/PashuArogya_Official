import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/vet_doctor_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_veterinary_repository.dart';
import 'vet_chat_screen.dart';
import 'vet_profile_screen.dart';

class FindVetScreen extends StatefulWidget {
  const FindVetScreen({super.key});

  @override
  State<FindVetScreen> createState() => _FindVetScreenState();
}

class _FindVetScreenState extends State<FindVetScreen> {
  String _selectedFilter = 'All';
  final _searchController = TextEditingController();
  final _repository = BackendVeterinaryRepository();
  List<VetDoctor> _doctors = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNearby();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VetDoctor> _getFilteredVets() {
    final query = _searchController.text.trim().toLowerCase();
    final allVets = _doctors;

    return allVets.where((vet) {
      final matchesSearch =
          query.isEmpty ||
          vet.name.toLowerCase().contains(query) ||
          vet.qualification.toLowerCase().contains(query) ||
          vet.clinic.name.toLowerCase().contains(query) ||
          vet.clinic.address.toLowerCase().contains(query) ||
          vet.tags.any((t) => t.toLowerCase().contains(query));

      if (!matchesSearch) return false;

      if (_selectedFilter == 'Nearby') {
        return vet.distanceKm <= 5.0;
      } else if (_selectedFilter == 'Online') {
        return vet.isAvailable;
      }
      return true;
    }).toList();
  }

  Future<void> _loadNearby() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const BackendApiException(
          code: 'LOCATION_PERMISSION_DENIED',
          message:
              'Location permission is required to find nearby veterinarians.',
          statusCode: 403,
        );
      }
      final position = await Geolocator.getCurrentPosition();
      final rows = await _repository.findNearby(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      final doctors = rows.map(VetDoctor.fromBackend).toList();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _isLoading = false;
        });
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _isLoading = false;
        });
      }
    } on Exception catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Your location could not be read. Please check location settings and retry.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredVets = _getFilteredVets();
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          'Find Veterinarian',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Brand.forest),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadNearby,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Search & Filter Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              'Search by doctor, clinic, or specialization...',
                          hintStyle: TextStyle(
                            color: isDark ? Brand.darkMuted : Brand.muted,
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                          ),
                          fillColor: isDark ? Brand.darkCard : Brand.cream,
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: isDark ? Brand.darkBorder : Brand.border,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: ['All', 'Nearby', 'Online'].map((f) {
                          final isSelected = _selectedFilter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: isSelected,
                              selectedColor: isDark
                                  ? Brand.darkPale
                                  : Brand.pale,
                              backgroundColor: isDark
                                  ? Brand.darkCard
                                  : Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? (isDark
                                          ? const Color(0xFF86EFAC)
                                          : Brand.green)
                                    : (isDark ? Brand.darkMuted : Brand.ink),
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? (isDark
                                          ? const Color(0xFF86EFAC)
                                          : Brand.green)
                                    : (isDark
                                          ? Brand.darkBorder
                                          : Brand.border),
                              ),
                              onSelected: (val) {
                                if (val) setState(() => _selectedFilter = f);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // Vet Cards List
                Expanded(
                  child: filteredVets.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.medical_services_outlined,
                                size: 48,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No veterinarians found matching criteria',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : Brand.forest,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _selectedFilter = 'All');
                                },
                                child: const Text('Clear Filters'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                          itemCount: filteredVets.length,
                          itemBuilder: (context, index) {
                            final vet = filteredVets[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VetProfileScreen(vet: vet),
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(22),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Brand.darkCard
                                        : Brand.cream,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: isDark
                                          ? Brand.darkBorder
                                          : Brand.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 28,
                                            backgroundColor: isDark
                                                ? Brand.darkPale
                                                : Brand.pale,
                                            child: Text(
                                              vet.name.split(' ').length > 1
                                                  ? vet.name
                                                        .split(' ')[1]
                                                        .substring(0, 1)
                                                  : vet.name.substring(0, 1),
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w900,
                                                color: isDark
                                                    ? const Color(0xFF86EFAC)
                                                    : Brand.forest,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  vet.name,
                                                  style: TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w900,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Brand.forest,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${vet.qualification} • ${vet.experienceYears}+ Yrs Exp',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark
                                                        ? Brand.darkMuted
                                                        : Brand.muted,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.star_rounded,
                                                      color: Color(0xFFF59E0B),
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '${vet.rating} (${vet.reviewCount} reviews)',
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: isDark
                                                            ? const Color(
                                                                0xFFCBD5E1,
                                                              )
                                                            : Brand.ink,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (vet.isAvailable)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? Brand.darkPale
                                                    : Brand.green.withValues(
                                                        alpha: 0.12,
                                                      ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                'Available Now',
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: isDark
                                                      ? const Color(0xFF86EFAC)
                                                      : Brand.green,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Clinic Name & Distance
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.local_hospital_outlined,
                                            size: 14,
                                            color: isDark
                                                ? const Color(0xFF86EFAC)
                                                : Brand.green,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              vet.clinic.name,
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

                                      const SizedBox(height: 8),
                                      Divider(
                                        color: isDark
                                            ? Brand.darkBorder
                                            : Brand.border,
                                      ),
                                      const SizedBox(height: 8),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.location_on_outlined,
                                                size: 16,
                                                color: isDark
                                                    ? Brand.darkMuted
                                                    : Brand.muted,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${vet.distanceKm} km away',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isDark
                                                      ? Brand.darkMuted
                                                      : Brand.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              '₹${vet.fee} Consultation Fee',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: isDark
                                                    ? const Color(0xFF86EFAC)
                                                    : Brand.forest,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: vet.tags.map((tag) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? Brand.darkSurface
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isDark
                                                    ? Brand.darkBorder
                                                    : Brand.border,
                                              ),
                                            ),
                                            child: Text(
                                              tag,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: isDark
                                                    ? const Color(0xFFCBD5E1)
                                                    : Brand.ink,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),

                                      const SizedBox(height: 12),

                                      // Action Buttons: Chat & View Profile
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      VetProfileScreen(
                                                        vet: vet,
                                                      ),
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.person_outline_rounded,
                                                size: 16,
                                              ),
                                              label: const Text('View Profile'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: isDark
                                                    ? Colors.white
                                                    : Brand.forest,
                                                side: BorderSide(
                                                  color: isDark
                                                      ? Brand.darkBorder
                                                      : Brand.border,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                textStyle: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => VetChatScreen(
                                                    doctor: vet,
                                                  ),
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons
                                                    .chat_bubble_outline_rounded,
                                                size: 16,
                                              ),
                                              label: Text(
                                                AppLanguage.tr(
                                                  en: 'Chat',
                                                  mr: 'चॅट',
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Brand.green,
                                                foregroundColor: Colors.white,
                                                elevation: 1,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                textStyle: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                ),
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
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
