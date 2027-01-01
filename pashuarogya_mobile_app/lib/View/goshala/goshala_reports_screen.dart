import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_goshala_repository.dart';

/// Server-backed Goshala Analytics & Reports screen.
/// All metrics are computed exclusively from Spring Boot / PostgreSQL records.
class GoshalaReportsScreen extends StatefulWidget {
  const GoshalaReportsScreen({required this.state, super.key});

  final AppState state;

  @override
  State<GoshalaReportsScreen> createState() => _GoshalaReportsScreenState();
}

class _GoshalaReportsScreenState extends State<GoshalaReportsScreen> {
  final BackendGoshalaRepository _repository = BackendGoshalaRepository();

  static const List<(String, String)> _periods = [
    ('TODAY', 'Today'),
    ('WEEK', 'This Week'),
    ('MONTH', 'This Month'),
    ('LAST_MONTH', 'Last Month'),
    ('YEAR', 'This Year'),
  ];

  String _selectedPeriod = 'MONTH';
  bool _loading = true;
  String? _error;
  Map<String, Object?>? _summary;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repository.getReportsSummary(period: _selectedPeriod);
      if (!mounted) return;
      setState(() => _summary = data);
    } on BackendApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on Object {
      if (!mounted) return;
      setState(() => _error = 'Could not load Goshala analytics from the server.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _intVal(Map<String, Object?> data, String key) {
    final v = data[key];
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE5EAE6);
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    final data = _summary;
    final inv = data?['inventory'] is Map
        ? Map<String, Object?>.from(data!['inventory']! as Map)
        : const <String, Object?>{};

    final totalAnimals = data == null ? 0 : _intVal(data, 'totalAnimals');
    final newIntake = data == null ? 0 : _intVal(data, 'newIntake');
    final openCases = data == null ? 0 : _intVal(data, 'openHealthCases');
    final periodCases = data == null ? 0 : _intVal(data, 'periodHealthCases');
    final vaccinated = data == null ? 0 : _intVal(data, 'vaccinatedAnimals');
    final vaccPct = data == null ? 0 : _intVal(data, 'vaccinationPct');
    final pendingSupply = data == null ? 0 : _intVal(data, 'pendingSupplyRequests');
    final pendingPledges = data == null ? 0 : _intVal(data, 'pendingPledges');
    final volunteers = data == null ? 0 : _intVal(data, 'volunteersCount');
    final volunteersOnDuty = data == null ? 0 : _intVal(data, 'volunteersOnDuty');
    final activeCamps = data == null ? 0 : _intVal(data, 'activeCamps');
    final shelterCap = _intVal(inv, 'shelterCapacity');
    final foodAvail = _intVal(inv, 'foodAvailableKg');
    final foodCap = _intVal(inv, 'foodCapacityKg');
    final medAvail = _intVal(inv, 'medicineAvailableUnits');
    final medCap = _intVal(inv, 'medicineCapacityUnits');

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Goshala Analytics',
          style: TextStyle(
            fontSize: 19.5,
            fontWeight: FontWeight.w900,
            color: titleColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: titleColor),
            onPressed: _loading ? null : _loadReport,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadReport,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          children: [
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _periods.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final entry = _periods[idx];
                  final selected = _selectedPeriod == entry.$1;
                  return ChoiceChip(
                    selected: selected,
                    label: Text(entry.$2),
                    onSelected: (_) {
                      setState(() => _selectedPeriod = entry.$1);
                      _loadReport();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadReport,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                'Live server window: ${data?['startDate'] ?? ''} to ${data?['endDate'] ?? ''} (UTC)',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                children: [
                  _kpiCard('Total Animals', '$totalAnimals',
                      shelterCap > 0 ? 'of $shelterCap capacity' : 'owned now',
                      Brand.green, cardBg, border, titleColor, muted),
                  _kpiCard('Completed Intake', '$newIntake', 'selected period',
                      const Color(0xFF2563EB), cardBg, border, titleColor, muted),
                  _kpiCard('Open Health Cases', '$openCases',
                      '$periodCases new in period',
                      const Color(0xFFDC2626), cardBg, border, titleColor, muted),
                  _kpiCard('Vaccination', '$vaccPct%',
                      '$vaccinated / $totalAnimals animals',
                      const Color(0xFF0F766E), cardBg, border, titleColor, muted),
                ],
              ),
              const SizedBox(height: 14),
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
                      'Operations Snapshot',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _detailRow('Pending Supply Requests', '$pendingSupply',
                        const Color(0xFFD97706), titleColor, muted),
                    _detailRow('Pending Donation Pledges', '$pendingPledges',
                        const Color(0xFF0284C7), titleColor, muted),
                    _detailRow('Volunteers (On Duty / Total)',
                        '$volunteersOnDuty / $volunteers',
                        Brand.green, titleColor, muted),
                    _detailRow('Active Medical Camps', '$activeCamps',
                        const Color(0xFF7C3AED), titleColor, muted),
                    _detailRow('Food Stock', '$foodAvail / $foodCap kg',
                        const Color(0xFF15803D), titleColor, muted),
                    _detailRow('Medicine Stock', '$medAvail / $medCap units',
                        const Color(0xFF0284C7), titleColor, muted),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(
    String label,
    String value,
    String sub,
    Color accent,
    Color cardBg,
    Color border,
    Color titleColor,
    Color muted,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    Color dotColor,
    Color titleColor,
    Color muted,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
        ],
      ),
    );
  }
}
