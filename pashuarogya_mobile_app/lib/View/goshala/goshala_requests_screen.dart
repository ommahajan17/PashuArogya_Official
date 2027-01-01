import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_goshala_repository.dart';

enum GoshalaRequestCategory { shelter, rescue, donation }

extension GoshalaRequestCategoryLabel on GoshalaRequestCategory {
  String get label => switch (this) {
    GoshalaRequestCategory.shelter => 'Shelter',
    GoshalaRequestCategory.rescue => 'Rescue',
    GoshalaRequestCategory.donation => 'Donation',
  };

  IconData get icon => switch (this) {
    GoshalaRequestCategory.shelter => Icons.home_work_outlined,
    GoshalaRequestCategory.rescue => Icons.emergency_outlined,
    GoshalaRequestCategory.donation => Icons.volunteer_activism_outlined,
  };

  Color get color => switch (this) {
    GoshalaRequestCategory.shelter => Brand.green,
    GoshalaRequestCategory.rescue => const Color(0xFFDC2626),
    GoshalaRequestCategory.donation => const Color(0xFFD97706),
  };
}

class _ShelterRequestItem {
  _ShelterRequestItem({
    required this.id,
    required this.category,
    required this.title,
    required this.fromName,
    required this.locationDistance,
    required this.phone,
    required this.species,
    required this.breed,
    required this.description,
    required this.photoAsset,
    this.timeAgo = 'Today',
  });

  final String id;
  final GoshalaRequestCategory category;
  final String title;
  final String fromName;
  final String locationDistance;
  final String phone;
  final String species;
  final String breed;
  final String description;
  final String photoAsset;
  final String timeAgo;
  String status = 'Pending'; // 'Pending', 'Accepted', 'Rejected'
}

/// Goshala Tab 3 — Shelter Requests matching reference UI:
/// - Centered "Shelter Requests" header with Back arrow on left
/// - 4-segment pill filter bar: All | Shelter | Rescue | Donation
/// - Clean cards with pastoral thumbnail, bold title, sender name,
///   location/distance, and soft-tinted Accept / Reject pill buttons.
class GoshalaRequestsScreen extends StatefulWidget {
  const GoshalaRequestsScreen({
    required this.state,
    this.onNavigate,
    this.onBack,
    this.initialFilter = 'All',
    this.showBackButton = false,
    super.key,
  });

  final AppState state;
  final ValueChanged<int>? onNavigate;
  final VoidCallback? onBack;
  final String initialFilter;
  final bool showBackButton;

  @override
  State<GoshalaRequestsScreen> createState() => _GoshalaRequestsScreenState();
}

class _GoshalaRequestsScreenState extends State<GoshalaRequestsScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static const List<String> _filters = ['All', 'Shelter', 'Rescue', 'Donation'];

  late String _selectedFilter;

  final List<_ShelterRequestItem> _requests = [];
  final _goshalaRepository = BackendGoshalaRepository();
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedFilter = _filters.contains(widget.initialFilter)
        ? widget.initialFilter
        : 'All';
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final rows = await _goshalaRepository.getRequests();
      final mapped = rows.map(_requestFromBackend).toList();
      if (mounted) {
        setState(() {
          _requests
            ..clear()
            ..addAll(mapped);
          _isLoading = false;
          _error = null;
        });
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _isLoading = false;
        });
      }
    }
  }

  _ShelterRequestItem _requestFromBackend(Map<String, Object?> row) {
    final status = (row['status']?.toString() ?? 'PENDING').toUpperCase();
    final village = row['farmer_village']?.toString().trim() ?? '';
    final district = row['farmer_district']?.toString().trim() ?? '';
    final loc = [
      if (village.isNotEmpty) village,
      if (district.isNotEmpty) district,
    ].join(', ');
    final animalName = row['animal_name']?.toString().trim() ?? '';
    final species = row['species']?.toString().trim() ?? 'Animal';
    final breed = row['breed']?.toString().trim() ?? '';
    final item = _ShelterRequestItem(
      id: row['id']?.toString() ?? '',
      category: GoshalaRequestCategory.shelter,
      title: animalName.isNotEmpty
          ? 'Intake: $animalName ($species)'
          : 'Animal intake request',
      fromName: row['farmer_name']?.toString() ?? 'Farmer',
      locationDistance: loc.isNotEmpty ? loc : 'Location unavailable',
      phone: row['farmer_mobile']?.toString() ?? 'Not provided',
      species: species,
      breed: breed.isNotEmpty ? breed : animalName,
      description: row['reason']?.toString() ?? 'No reason supplied.',
      photoAsset: 'assets/images/onboarding_better_care.png',
      timeAgo:
          row['requested_at']?.toString() ?? 'Server timestamp unavailable',
    );
    item.status = switch (status) {
      'ACCEPTED' => 'Accepted',
      'COMPLETED' => 'Completed',
      'REJECTED' => 'Rejected',
      _ => 'Pending',
    };
    return item;
  }

  Future<void> _completeIntake(_ShelterRequestItem item) async {
    try {
      await _goshalaRepository.complete(item.id);
      if (!mounted) return;
      setState(() => item.status = 'Completed');
      await AnimalsController().refreshFromBackend();
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Intake completed and animal transferred to your Goshala.'),
          backgroundColor: Brand.forest,
        ),
      );
      widget.onNavigate?.call(1);
    } on BackendApiException catch (error) {
      if (mounted) {
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  List<_ShelterRequestItem> get _filteredRequests {
    if (_selectedFilter == 'All') return _requests;
    return _requests
        .where(
          (r) =>
              r.category.label.toLowerCase() == _selectedFilter.toLowerCase(),
        )
        .toList();
  }

  Future<void> _updateStatus(_ShelterRequestItem item, String newStatus) async {
    final accept = newStatus == 'Accepted';
    try {
      await _goshalaRepository.respond(
        requestId: item.id,
        accept: accept,
        reason: accept ? null : 'Rejected from the Goshala app.',
      );
      if (!mounted) return;
      setState(() => item.status = newStatus);
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
      return;
    }

    final isAccepted = newStatus == 'Accepted';
    final canAddToAnimals = isAccepted;

    final message = '${item.id} marked as $newStatus';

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
        backgroundColor: isAccepted ? Brand.forest : Colors.red.shade700,
        duration: const Duration(seconds: 5),
        persist: false,
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: canAddToAnimals
            ? const EdgeInsets.fromLTRB(14, 2, 6, 2)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        actionOverflowThreshold: 0.65,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: canAddToAnimals
            ? SnackBarAction(
                label: 'Add to Animals',
                textColor: const Color(0xFF86EFAC),
                onPressed: () async {
                  try {
                    await _goshalaRepository.complete(item.id);
                    if (!mounted) return;
                    await AnimalsController().refreshFromBackend();
                    widget.onNavigate?.call(1);
                  } on BackendApiException catch (error) {
                    if (mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error.message)));
                    }
                  }
                },
              )
            : null,
      ),
    );
  }

  void _showRequestDetails(_ShelterRequestItem item, bool isDark) {
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5ECE7);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      item.photoAsset,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.category.label} • ${item.id} • ${item.timeAgo}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: item.category.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _detailLine('From', item.fromName, isDark),
              _detailLine('Location', item.locationDistance, isDark),
              _detailLine('Contact', item.phone, isDark),
              _detailLine('Details', '${item.species} • ${item.breed}', isDark),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : const Color(0xFFF8FAF8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Text(
                  item.description,
                  style: TextStyle(fontSize: 13, height: 1.4, color: muted),
                ),
              ),
              const SizedBox(height: 16),
              if (item.status == 'Pending')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _updateStatus(item, 'Rejected');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: BorderSide(color: Colors.red.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _updateStatus(item, 'Accepted');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0B6B2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Accept',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: titleColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Status: ${item.status} • Close',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailLine(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Brand.darkMuted : const Color(0xFF4B5563),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF111827),
              ),
            ),
          ),
        ],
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

    final visible = _filteredRequests;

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
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Back',
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else if (widget.onBack != null) {
                widget.onBack!();
              } else {
                widget.onNavigate?.call(0);
              }
            },
          ),
          title: Text(
            'Shelter Requests',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // 4-Segment Pill Bar matching reference image: All | Shelter | Rescue | Donation
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Container(
                  key: const Key('goshala_requests_filter_bar'),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F2),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark
                          ? Brand.darkBorder
                          : const Color(0xFFE3EAE5),
                    ),
                  ),
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF0B6B2E)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.center,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                filter,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark
                                            ? const Color(0xFFCBD5E1)
                                            : const Color(0xFF374151)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Shelter Request Cards matching reference UI
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: muted),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadRequests,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : visible.isEmpty
                    ? Center(
                        child: Text(
                          _selectedFilter == 'All'
                              ? 'No requests yet.'
                              : 'No $_selectedFilter requests yet.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, idx) {
                          final item = visible[idx];
                          final isPending = item.status == 'Pending';
                          final isAccepted = item.status == 'Accepted';

                          return Material(
                            key: Key('shelter_request_card_${item.id}'),
                            color: cardBg,
                            elevation: isDark ? 0 : 0.8,
                            shadowColor: Colors.black.withValues(alpha: 0.04),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(color: border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _showRequestDetails(item, isDark),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Pastoral rounded-square thumbnail matching reference image
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        width: 66,
                                        height: 66,
                                        color: isDark
                                            ? Brand.darkSurface
                                            : const Color(0xFFEAFBF0),
                                        child: Image.asset(
                                          item.photoAsset,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Title, From, Location & Accept/Reject pills
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w900,
                                              color: titleColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'From: ${item.fromName}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: muted,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      item.locationDistance,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: muted.withValues(
                                                          alpha: 0.9,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (isPending) ...[
                                                _RequestActionPill(
                                                  key: Key(
                                                    'shelter_req_accept_${item.id}',
                                                  ),
                                                  label: 'Accept',
                                                  bg: isDark
                                                      ? const Color(0xFF102A1E)
                                                      : const Color(0xFFE6F9EC),
                                                  fg: isDark
                                                      ? const Color(0xFF4ADE80)
                                                      : const Color(0xFF0B6B2E),
                                                  onTap: () => _updateStatus(
                                                    item,
                                                    'Accepted',
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                _RequestActionPill(
                                                  key: Key(
                                                    'shelter_req_reject_${item.id}',
                                                  ),
                                                  label: 'Reject',
                                                  bg: isDark
                                                      ? const Color(0xFF331619)
                                                      : const Color(0xFFFEECEC),
                                                  fg: isDark
                                                      ? const Color(0xFFF87171)
                                                      : const Color(0xFFDC2626),
                                                  onTap: () => _updateStatus(
                                                    item,
                                                    'Rejected',
                                                  ),
                                                ),
                                              ] else if (isAccepted) ...[
                                                _RequestActionPill(
                                                  key: Key(
                                                    'shelter_req_complete_${item.id}',
                                                  ),
                                                  label: 'Complete Intake',
                                                  bg: isDark
                                                      ? const Color(0xFF102A1E)
                                                      : const Color(0xFFE6F9EC),
                                                  fg: isDark
                                                      ? const Color(0xFF4ADE80)
                                                      : const Color(0xFF0B6B2E),
                                                  onTap: () =>
                                                      _completeIntake(item),
                                                ),
                                              ] else
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: item.status ==
                                                            'Completed'
                                                        ? (isDark
                                                              ? const Color(
                                                                  0xFF102A1E,
                                                                )
                                                              : const Color(
                                                                  0xFFE6F9EC,
                                                                ))
                                                        : (isDark
                                                              ? const Color(
                                                                  0xFF331619,
                                                                )
                                                              : const Color(
                                                                  0xFFFEECEC,
                                                                )),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    item.status,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: item.status ==
                                                              'Completed'
                                                          ? (isDark
                                                                ? const Color(
                                                                    0xFF4ADE80,
                                                                  )
                                                                : const Color(
                                                                    0xFF0B6B2E,
                                                                  ))
                                                          : (isDark
                                                                ? const Color(
                                                                    0xFFF87171,
                                                                  )
                                                                : const Color(
                                                                    0xFFDC2626,
                                                                  )),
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
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestActionPill extends StatelessWidget {
  const _RequestActionPill({
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
    super.key,
  });

  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
