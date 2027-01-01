import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_adoption_model.dart';
import '../../Model/goshala/goshala_model.dart';
import 'goshala_widgets.dart';
import 'shelter_request_screen.dart';

class GoshalaDetailsScreen extends StatefulWidget {
  const GoshalaDetailsScreen({required this.goshala, super.key});
  final Goshala goshala;

  @override
  State<GoshalaDetailsScreen> createState() => _GoshalaDetailsScreenState();
}

class _GoshalaDetailsScreenState extends State<GoshalaDetailsScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['About', 'Photos', 'Facilities', 'Reviews'];

  void _callGoshala() {
    final isDark = Brand.isDark(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.call_rounded, color: Brand.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Call ${widget.goshala.name}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Direct Phone: ${widget.goshala.phone}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Brand.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Location: ${widget.goshala.location}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Goshala helpline is available 24x7 for emergency animal rescue & admission inquiry.',
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              foregroundColor: isDark ? Brand.darkMuted : Brand.muted,
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final cleaned = widget.goshala.phone.replaceAll(
                RegExp(r'[^0-9+]'),
                '',
              );
              if (cleaned.length < 7) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No valid phone number available for this shelter.'),
                  ),
                );
                return;
              }
              try {
                await launchUrl(Uri(scheme: 'tel', path: cleaned));
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Could not open dialer. Dial ${widget.goshala.phone} directly.',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.call, size: 16),
            label: const Text('Call Now'),
            style: ElevatedButton.styleFrom(backgroundColor: Brand.green),
          ),
        ],
      ),
    );
  }

  void _onRequestSupport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShelterRequestScreen(goshala: widget.goshala),
      ),
    );
  }

  Future<void> _onApplyForAdoption() async {
    final isDark = Brand.isDark(context);
    final controller = AnimalsController();
    GoshalaAdoptionRepository.instance.ensureAdoptionSeedAnimals(controller);
    final available =
        GoshalaAdoptionRepository.instance.getAvailableAnimals(controller);

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No adoption-ready animals available right now.'),
          backgroundColor: Brand.forest,
        ),
      );
      return;
    }

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FarmerAdoptionRequestSheet(
        goshalaName: widget.goshala.name,
        availableAnimals: available,
        isDark: isDark,
      ),
    );

    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Adoption request sent to ${widget.goshala.name}!',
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Brand.forest),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Goshala Details',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                // Hero Banner Image
                GoshalaBannerImage(bannerUrl: widget.goshala.bannerUrl),
                const SizedBox(height: 16),

                // Name
                Text(
                  widget.goshala.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : Brand.forest,
                  ),
                ),
                const SizedBox(height: 6),

                // Rating & Review count
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      widget.goshala.rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${widget.goshala.reviewCount} reviews)',
                      style: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Location Pin & Distance
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: Brand.green, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.goshala.location,
                        style: TextStyle(fontSize: 13, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Service Tags Grid (2x2)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildServiceTag(
                      icon: Icons.check_circle_outline_rounded,
                      label: 'Shelter Support',
                      isDark: isDark,
                    ),
                    _buildServiceTag(
                      icon: Icons.favorite_border_rounded,
                      label: 'Veterinary Care',
                      isDark: isDark,
                    ),
                    _buildServiceTag(
                      icon: Icons.restaurant_rounded,
                      label: 'Food & Nutrition',
                      isDark: isDark,
                    ),
                    _buildServiceTag(
                      icon: Icons.edit_note_rounded,
                      label: 'Adoption Programs',
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tab Bar Row
                _buildSegmentedTabBar(isDark),
                const SizedBox(height: 16),

                // Tab Content
                _buildTabContent(isDark),
              ],
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : Colors.white,
              border: Border(top: BorderSide(color: isDark ? Brand.darkBorder : Brand.border)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Call button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _callGoshala,
                      icon: const Icon(Icons.call_rounded, size: 17),
                      label: const Text(
                        'Call',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? Brand.darkCard : Brand.forest,
                        foregroundColor: isDark ? const Color(0xFF86EFAC) : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: isDark ? Brand.darkBorder : Colors.transparent),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Adopt Animal button -> sends request to Goshala's Adoption Requests
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      key: const Key('farmer_goshala_adopt_btn'),
                      onPressed: _onApplyForAdoption,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        side: BorderSide(
                          color: isDark ? const Color(0xFF166534) : Brand.green,
                          width: 1.4,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        'Adopt',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Request Support button
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: _onRequestSupport,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Brand.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Request Support',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceTag({required IconData icon, required String label, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkPale : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Brand.darkSurface : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: List.generate(_tabs.length, (idx) {
          final isSelected = _selectedTabIndex == idx;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTabIndex = idx),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? (isDark ? Brand.darkCard : Colors.white) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  _tabs[idx],
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected
                        ? (isDark ? const Color(0xFF86EFAC) : Brand.forest)
                        : (isDark ? Brand.darkMuted : Brand.muted),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent(bool isDark) {
    switch (_selectedTabIndex) {
      case 0:
        return _buildAboutTab(isDark);
      case 1:
        return _buildPhotosTab(isDark);
      case 2:
        return _buildFacilitiesTab(isDark);
      case 3:
        return _buildReviewsTab(isDark);
      default:
        return _buildAboutTab(isDark);
    }
  }

  Widget _buildAboutTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        Text(
          widget.goshala.about,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),

        // Facilities Header
        Text(
          'Facilities',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        const SizedBox(height: 12),

        // Facility Cards
        _buildFacilityTile(
          icon: Icons.cottage_rounded,
          title: 'Shelter Capacity',
          value: widget.goshala.facilities['Shelter Capacity'] ?? '${widget.goshala.shelterCapacity} animals',
          isDark: isDark,
        ),
        const SizedBox(height: 8),

        _buildFacilityTile(
          icon: Icons.check_circle_rounded,
          title: 'Veterinary Care',
          value: widget.goshala.facilities['Veterinary Care'] ?? 'Available',
          isDark: isDark,
        ),
        const SizedBox(height: 8),

        _buildFacilityTile(
          icon: Icons.restaurant_rounded,
          title: 'Food & Nutrition',
          value: widget.goshala.facilities['Food & Nutrition'] ?? 'Available',
          isDark: isDark,
        ),
        const SizedBox(height: 8),

        _buildFacilityTile(
          icon: Icons.favorite_rounded,
          title: 'Adoption Program',
          value: widget.goshala.facilities['Adoption Program'] ?? 'Available',
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildFacilityTile({
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sanctuary & Cattle Enclosures',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.25,
          ),
          itemCount: widget.goshala.photos.isNotEmpty ? widget.goshala.photos.length : 3,
          itemBuilder: (context, idx) {
            final url = idx < widget.goshala.photos.length
                ? widget.goshala.photos[idx]
                : widget.goshala.bannerUrl;
            return GoshalaThumbnail(
              imageUrl: url,
              width: double.infinity,
              height: double.infinity,
              borderRadius: 12,
            );
          },
        ),
      ],
    );
  }

  Widget _buildFacilitiesTab(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detailed On-Site Amenities',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
        ),
        const SizedBox(height: 10),
        _buildDetailedAmenity('Dedicated Quarantine Shed for infectious or new cattle intake.', isDark),
        _buildDetailedAmenity('24/7 Clean fresh drinking water troughs with automatic floats.', isDark),
        _buildDetailedAmenity('Chaffing machine and silaged green fodder storage bank.', isDark),
        _buildDetailedAmenity('Qualified veterinary doctor on-duty for medical emergencies.', isDark),
        _buildDetailedAmenity('Digital RFID tag scanner and automated health records sync.', isDark),
      ],
    );
  }

  Widget _buildDetailedAmenity(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, color: isDark ? const Color(0xFF86EFAC) : Brand.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFCBD5E1) : Brand.ink, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab(bool isDark) {
    final reviews = const <Map<String, Object>>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Farmer Feedback',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Brand.forest),
            ),
            Text(
              '${reviews.length} Reviews',
              style: TextStyle(fontSize: 12, color: isDark ? Brand.darkMuted : Brand.muted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
            ),
            child: Text(
              'No verified reviews yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Brand.darkMuted : Brand.muted,
              ),
            ),
          ),
        ...reviews.map((rev) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Brand.darkCard : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        rev['name'] as String,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: isDark ? Colors.white : Brand.ink,
                        ),
                      ),
                      Text(
                        rev['time'] as String,
                        style: TextStyle(fontSize: 11, color: isDark ? Brand.darkMuted : Brand.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: i < (rev['rating'] as int)
                            ? const Color(0xFFF59E0B)
                            : (isDark ? Colors.white24 : Colors.grey.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rev['comment'] as String,
                    style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFFCBD5E1) : Brand.ink),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _FarmerAdoptionRequestSheet extends StatefulWidget {
  const _FarmerAdoptionRequestSheet({
    required this.goshalaName,
    required this.availableAnimals,
    required this.isDark,
  });

  final String goshalaName;
  final List<Animal> availableAnimals;
  final bool isDark;

  @override
  State<_FarmerAdoptionRequestSheet> createState() =>
      _FarmerAdoptionRequestSheetState();
}

class _FarmerAdoptionRequestSheetState
    extends State<_FarmerAdoptionRequestSheet> {
  late Animal _selectedAnimal;
  late final TextEditingController _farmerNameCtrl;
  late final TextEditingController _villageCtrl;
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedAnimal = widget.availableAnimals.first;
    final state = AppState.instance;
    _farmerNameCtrl = TextEditingController(text: state.resolvedUserName);
    final loc = [
      if (state.village != null && state.village!.trim().isNotEmpty)
        state.village!.trim(),
      if (state.district != null && state.district!.trim().isNotEmpty)
        state.district!.trim(),
    ].join(', ');
    _villageCtrl = TextEditingController(
      text: loc.isNotEmpty ? loc : 'Haveli, Pune',
    );
    _phoneCtrl.text = state.phone?.trim().isNotEmpty == true
        ? state.phone!.trim()
        : '+91 98765 43210';
    _reasonCtrl.text =
        'Verified dairy farm with clean shelter shed, green fodder, and regular veterinary care.';
  }

  @override
  void dispose() {
    _farmerNameCtrl.dispose();
    _villageCtrl.dispose();
    _phoneCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await GoshalaAdoptionRepository.instance.submitFarmerAdoptionRequest(
      animal: _selectedAnimal,
      farmerName: _farmerNameCtrl.text.trim(),
      farmerVillage: _villageCtrl.text.trim(),
      farmerPhone: _phoneCtrl.text.trim(),
      farmDetails: 'Farmer Adoption Application',
      reason: _reasonCtrl.text.trim(),
    );
    if (mounted) Navigator.pop(context, true);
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
                'Apply for Adoption — ${widget.goshalaName}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Animal>(
                key: const Key('farmer_adoption_animal_dropdown'),
                initialValue: _selectedAnimal,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select Adoption-Ready Animal',
                ),
                items: widget.availableAnimals
                    .map(
                      (a) => DropdownMenuItem<Animal>(
                        value: a,
                        child: Text(
                          '${a.name} (${a.species} • ${a.age})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedAnimal = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _farmerNameCtrl,
                decoration: const InputDecoration(labelText: 'Farmer Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _villageCtrl,
                decoration: const InputDecoration(labelText: 'Village / District'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _reasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Farm & Care Readiness Notes',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('farmer_adoption_submit_btn'),
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0B6B2E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Submit Adoption Request',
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
