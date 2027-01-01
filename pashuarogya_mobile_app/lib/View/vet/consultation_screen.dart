import 'package:material_ui/material_ui.dart';

import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import 'farmer_location_map_screen.dart';

class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({
    this.doctorName = 'Veterinarian',
    this.animalName = 'Livestock',
    this.animalId = '',
    this.initialTab = 0,
    this.farmerLocation,
    this.prescriptions = const [],
    super.key,
  });

  final String doctorName;
  final String animalName;
  final String animalId;
  final int initialTab;
  final FarmerLocation? farmerLocation;
  final List<Map<String, Object?>> prescriptions;

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          widget.doctorName,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Brand.forest),
        elevation: 0,
        actions: [
          if (widget.farmerLocation != null &&
              widget.farmerLocation!.latitude != 0 &&
              widget.farmerLocation!.longitude != 0)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FarmerLocationMapScreen(
                        location: widget.farmerLocation!,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.directions_rounded, size: 17),
                label: const Text(
                  'Farm Map',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFF86EFAC)
                      : Brand.green,
                ),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
          unselectedLabelColor: isDark ? Brand.darkMuted : Brand.muted,
          indicatorColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(icon: Icon(Icons.videocam_off_outlined), text: 'Video'),
            Tab(icon: Icon(Icons.receipt_long_rounded), text: 'Prescriptions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVideoUnavailableTab(isDark),
          _buildPrescriptionTab(isDark),
        ],
      ),
    );
  }

  Widget _buildVideoUnavailableTab(bool isDark) {
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.videocam_off_rounded,
                size: 46,
                color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
              ),
              const SizedBox(height: 12),
              Text(
                'Live Video Calling Not Configured',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Real-time WebRTC video signaling is not enabled on this server yet. '
                'Please use Consultation Chat messages or call the farmer/veterinarian directly.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted, height: 1.4),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Go Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : Brand.forest,
                  side: BorderSide(
                    color: isDark ? Brand.darkBorder : Brand.green,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrescriptionTab(bool isDark) {
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    if (widget.prescriptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined, size: 46, color: muted),
              const SizedBox(height: 10),
              Text(
                'No prescriptions recorded yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Verified prescriptions issued by the assigned veterinarian for ${widget.animalName} will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: widget.prescriptions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final rx = widget.prescriptions[idx];
        final notes = rx['notes']?.toString() ?? '';
        final itemsRaw = rx['items'];
        final items = itemsRaw is List ? itemsRaw : const [];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? Brand.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prescription ${rx['id'] ?? ''}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: titleColor,
                ),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(notes, style: TextStyle(fontSize: 12.5, color: muted)),
              ],
              const SizedBox(height: 8),
              ...items.whereType<Map>().map((it) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• ${it['medicine'] ?? it['name'] ?? 'Item'} — ${it['dosage'] ?? ''} ${it['duration'] ?? ''}'
                        .trim(),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white : Brand.ink,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
