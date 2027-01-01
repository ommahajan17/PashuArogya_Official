import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/brand.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_health_repository.dart';

enum TimelineFilter { all, health, vaccination, treatment }

class HealthTimelineScreen extends StatefulWidget {
  const HealthTimelineScreen({this.animal, super.key});
  final Animal? animal;

  @override
  State<HealthTimelineScreen> createState() => _HealthTimelineScreenState();
}

class _HealthTimelineScreenState extends State<HealthTimelineScreen> {
  TimelineFilter _filter = TimelineFilter.all;
  final _repository = BackendHealthRepository();
  bool _isLoading = true;
  String? _loadError;
  List<_TimelineItem> _events = const [];

  @override
  void initState() {
    super.initState();
    _loadPassport();
  }

  Future<void> _loadPassport() async {
    final animalId = widget.animal?.backendId;
    if (animalId == null || animalId.isEmpty) {
      _isLoading = false;
      _loadError = 'This animal is not linked to a backend health passport.';
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final passport = await _repository.getHealthPassport(animalId);
      _events = _passportEvents(passport);
    } on BackendApiException catch (error) {
      _loadError = error.message;
    } on Exception {
      _loadError = 'The health passport could not be loaded.';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<_TimelineItem> _passportEvents(Map<String, Object?> passport) {
    final events = <_TimelineItem>[];
    final cases = passport['healthCases'];
    if (cases is Map) {
      for (final item in _mapList(cases['content'])) {
        events.add(
          _TimelineItem(
            date: _date(item['createdAt']),
            title: 'Health case • ${_text(item['status'], 'OPEN')}',
            category: TimelineFilter.health,
            badge: _text(item['caseNumber'], 'Case'),
            badgeColor: const Color(0xFFE11D48),
            detail: _text(item['chiefComplaint'], 'No complaint recorded.'),
            icon: Icons.health_and_safety_rounded,
          ),
        );
      }
    }

    for (final item in _mapList(passport['vaccinations'])) {
      events.add(
        _TimelineItem(
          date: _date(item['administered_at']),
          title: 'Vaccination • ${_text(item['vaccine'], 'Recorded')}',
          category: TimelineFilter.vaccination,
          badge: _text(item['verification_status'], 'Unverified'),
          badgeColor: Brand.green,
          detail: [
            if (item['dose'] != null) 'Dose: ${item['dose']}',
            if (item['notes'] != null) item['notes'].toString(),
          ].join(' • '),
          icon: Icons.vaccines_rounded,
        ),
      );
    }
    for (final item in _mapList(passport['dewormingRecords'])) {
      events.add(
        _TimelineItem(
          date: _date(item['administered_at']),
          title: 'Deworming • ${_text(item['product'], 'Recorded')}',
          category: TimelineFilter.health,
          badge: _text(item['verification_status'], 'Unverified'),
          badgeColor: const Color(0xFF4B88C6),
          detail: _text(item['notes'], 'No additional notes.'),
          icon: Icons.medication_liquid_rounded,
        ),
      );
    }
    for (final item in _mapList(passport['diagnoses'])) {
      events.add(
        _TimelineItem(
          date: _date(item['created_at']),
          title: 'Veterinarian diagnosis',
          category: TimelineFilter.treatment,
          badge: _text(item['severity'], 'Clinical record'),
          badgeColor: const Color(0xFF8A6BB7),
          detail: [
            if (item['diagnosis'] != null) item['diagnosis'].toString(),
            if (item['clinical_findings'] != null)
              item['clinical_findings'].toString(),
            if (item['recommendations'] != null)
              item['recommendations'].toString(),
          ].join(' • '),
          icon: Icons.medical_services_rounded,
        ),
      );
    }
    for (final item in _mapList(passport['treatments'])) {
      events.add(
        _TimelineItem(
          date: _date(item['created_at']),
          title: 'Treatment • ${_text(item['status'], 'Recorded')}',
          category: TimelineFilter.treatment,
          badge: 'Treatment plan',
          badgeColor: const Color(0xFF8A6BB7),
          detail: _text(item['treatment_plan'], 'No treatment details.'),
          icon: Icons.medical_services_rounded,
        ),
      );
    }
    for (final item in _mapList(passport['followUps'])) {
      events.add(
        _TimelineItem(
          date: _date(item['scheduled_date']),
          title: 'Follow-up • ${_text(item['status'], 'Scheduled')}',
          category: TimelineFilter.health,
          badge: _text(item['follow_up_type'], 'Follow-up'),
          badgeColor: const Color(0xFF4B88C6),
          detail: _text(item['notes'], 'No additional notes.'),
          icon: Icons.event_note_rounded,
        ),
      );
    }
    for (final item in _mapList(passport['prescriptions'])) {
      events.add(
        _TimelineItem(
          date: _date(item['created_at']),
          title: 'Prescription • ${_text(item['status'], 'Recorded')}',
          category: TimelineFilter.treatment,
          badge: 'Veterinarian record',
          badgeColor: const Color(0xFF8A6BB7),
          detail: _text(item['instructions'], 'Prescription details unavailable.'),
          icon: Icons.receipt_long_rounded,
        ),
      );
    }

    events.sort((a, b) {
      final aDate = DateTime.tryParse(a.date);
      final bDate = DateTime.tryParse(b.date);
      if (aDate == null) return bDate == null ? 0 : 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return events;
  }

  static List<Map<String, Object?>> _mapList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, Object?>.from(item))
        .toList();
  }

  static String _text(Object? value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static String _date(Object? value) {
    final raw = value?.toString();
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    return parsed == null ? 'Date unavailable' : parsed.toLocal().toString();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AnimalsController();
    final targetAnimal = widget.animal != null
        ? (controller.findById(widget.animal!.id) ?? widget.animal!)
        : controller.defaultAnimal;

    final filtered = _events.where((e) {
      if (_filter == TimelineFilter.all) return true;
      return e.category == _filter;
    }).toList();

    final isDark = Brand.isDark(context);

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          targetAnimal != null ? '${targetAnimal.name}’s Health Passport' : 'Digital Health Passport',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Brand.forest,
        ),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh health passport',
            onPressed: _isLoading ? null : _loadPassport,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips Row (Horizontally Scrollable - 0 Overflow)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                _chip('All', TimelineFilter.all, isDark),
                const SizedBox(width: 8),
                _chip('Health', TimelineFilter.health, isDark),
                const SizedBox(width: 8),
                _chip('Vaccination', TimelineFilter.vaccination, isDark),
                const SizedBox(width: 8),
                _chip('Treatment', TimelineFilter.treatment, isDark),
              ],
            ),
          ),

          if (_isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _loadError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loadPassport,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (filtered.isEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkPale : Brand.green.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.assignment_outlined,
                          size: 36,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        targetAnimal != null ? 'No Clinical Records for ${targetAnimal.name}' : 'No Health Passport Records',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Official health checkups, prescriptions, and vaccines recorded by qualified veterinary doctors will be permanently displayed here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final isLast = index == filtered.length - 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Timeline Axis
                    Column(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: item.badgeColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: item.badgeColor, width: 2),
                          ),
                          child: Icon(item.icon, color: item.badgeColor, size: 20),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 70,
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),

                    // Card Content
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Brand.darkCard : Brand.cream,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark ? Brand.darkBorder : Brand.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: isDark ? Colors.white : Brand.forest,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.badgeColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.badge,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: item.badgeColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.date,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.detail,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: isDark ? const Color(0xFFCBD5E1) : Brand.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, TimelineFilter filter, bool isDark) {
    final active = _filter == filter;
    return InkWell(
      onTap: () => setState(() => _filter = filter),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? (isDark ? const Color(0xFF15803D) : Brand.green)
              : (isDark ? Brand.darkCard : Brand.cream),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? (isDark ? const Color(0xFF15803D) : Brand.green)
                : (isDark ? Brand.darkBorder : Brand.border),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active
                ? Colors.white
                : (isDark ? Brand.darkMuted : Brand.muted),
          ),
        ),
      ),
    );
  }
}

class _TimelineItem {
  const _TimelineItem({
    required this.date,
    required this.title,
    required this.category,
    required this.badge,
    required this.badgeColor,
    required this.detail,
    required this.icon,
  });
  final String date, title, badge, detail;
  final TimelineFilter category;
  final Color badgeColor;
  final IconData icon;
}

