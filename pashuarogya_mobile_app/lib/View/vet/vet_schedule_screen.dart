import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/vet/farmer_location_model.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_identity_repository.dart';
import '../../Services/backend_veterinary_repository.dart';
import 'consultation_screen.dart';
import 'farmer_location_map_screen.dart';

class VetScheduleScreen extends StatefulWidget {
  const VetScheduleScreen({this.onNavigate, super.key});
  final ValueChanged<int>? onNavigate;

  @override
  State<VetScheduleScreen> createState() => _VetScheduleScreenState();
}

class _VetScheduleScreenState extends State<VetScheduleScreen> {
  static const int _initialDaysCount = 60;
  static const double _dayCardWidth = 60.0;
  static const double _dayCardGap = 8.0;

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  late DateTime _today;
  late List<DateTime> _days;
  int _selectedDayIndex = 0;
  bool _isEmergencyOnline = true;
  bool _isSavingAvailability = false;
  final _identityRepository = BackendIdentityRepository();
  final _veterinaryRepository = BackendVeterinaryRepository();
  late final ScrollController _dateScrollController;

  late Map<String, List<_AppointmentSlot>> _appointmentsByDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _days = List.generate(
      _initialDaysCount,
      (index) => _today.add(Duration(days: index)),
    );
    _dateScrollController = ScrollController();
    _appointmentsByDate = {};
    _loadAvailability();
    _loadAssignments();
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailability() async {
    try {
      final profile = await _identityRepository.getCurrentProfile();
      final status = profile?['availability_status']?.toString();
      if (mounted && status != null) {
        setState(() => _isEmergencyOnline = status == 'AVAILABLE');
      }
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _loadAssignments() async {
    try {
      final assignments = await _veterinaryRepository.getAssignments();
      final loaded = <String, List<_AppointmentSlot>>{};
      for (final assignment in assignments) {
        final caseId = assignment['case_id']?.toString();
        if (caseId == null || caseId.isEmpty) continue;
        final createdAt = DateTime.tryParse(
          (assignment['created_at'] ?? assignment['assigned_at'] ?? '')
              .toString(),
        );
        final date = createdAt?.toLocal() ?? DateTime.now();
        final key = _dateKey(date);
        final animalName = assignment['animal_name']?.toString().trim();
        final animalCode = assignment['animal_code']?.toString().trim();
        final species = assignment['species']?.toString().trim();
        final farmerName = assignment['farmer_name']?.toString().trim();
        final farmerMobile = assignment['farmer_mobile']?.toString().trim();
        final farmerVillage = assignment['farmer_village']?.toString().trim();
        final farmerDistrict = assignment['farmer_district']?.toString().trim();
        final lat = (assignment['farmer_latitude'] as num?)?.toDouble() ?? 0;
        final lng = (assignment['farmer_longitude'] as num?)?.toDouble() ?? 0;
        final locText = [farmerVillage, farmerDistrict]
            .whereType<String>()
            .where((e) => e.isNotEmpty)
            .join(', ');
        final status =
            assignment['assignment_status']?.toString().toUpperCase() ??
            'PENDING';
        final labelAnimal =
            '${animalName?.isNotEmpty == true ? animalName : (species?.isNotEmpty == true ? species : 'Animal')} • Tag: ${animalCode?.isNotEmpty == true ? animalCode : caseId}';
        loaded
            .putIfAbsent(key, () => [])
            .add(
              _AppointmentSlot(
                time: status == 'PENDING'
                    ? 'Assignment pending'
                    : status == 'COMPLETED'
                    ? 'Completed'
                    : 'Assignment accepted',
                farmer: farmerName?.isNotEmpty == true
                    ? farmerName!
                    : 'Farmer',
                village: locText.isNotEmpty ? locText : 'Location not shared',
                animal: labelAnimal,
                type: status,
                reason:
                    assignment['chief_complaint']?.toString() ??
                    'No chief complaint supplied.',
                status: status,
                color: status == 'PENDING'
                    ? const Color(0xFFD97706)
                    : Brand.green,
                icon: Icons.assignment_rounded,
                location: FarmerLocation(
                  farmerName: farmerName?.isNotEmpty == true
                      ? farmerName!
                      : 'Farmer',
                  village: locText.isNotEmpty ? locText : 'Location not shared',
                  fullAddress: locText.isNotEmpty ? locText : 'Not provided',
                  landmark: 'Not provided',
                  phone: farmerMobile?.isNotEmpty == true
                      ? farmerMobile!
                      : 'Not provided',
                  latitude: lat,
                  longitude: lng,
                  animalSummary: labelAnimal,
                  caseId: caseId,
                  urgencyLabel: status,
                  accentColor: status == 'PENDING'
                      ? const Color(0xFFD97706)
                      : Brand.green,
                  approachRoad: 'Not provided',
                ),
              ),
            );
      }
      if (mounted) setState(() => _appointmentsByDate = loaded);
    } on BackendApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load assigned schedule.')),
        );
      }
    }
  }

  Future<void> _setAvailability(bool isAvailable) async {
    if (_isSavingAvailability) return;
    setState(() {
      _isSavingAvailability = true;
      _isEmergencyOnline = isAvailable;
    });
    try {
      await _veterinaryRepository.setAvailability(
        isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
      );
    } on BackendApiException catch (error) {
      if (mounted) {
        setState(() => _isEmergencyOnline = !isAvailable);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSavingAvailability = false);
    }
  }

  DateTime get _selectedDate => _days[_selectedDayIndex];

  String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List<_AppointmentSlot> get _currentDayAppointments =>
      _appointmentsByDate[_dateKey(_selectedDate)] ?? const [];

  List<FarmerLocation> get _currentDayLocations =>
      _currentDayAppointments.map((e) => e.location).toList();

  Map<String, List<_AppointmentSlot>> buildInitialSchedule() {
    String keyOffset(int offset) =>
        _dateKey(_today.add(Duration(days: offset)));

    return {
      // Day 0 — Today (4 appointments)
      keyOffset(0): [
        _AppointmentSlot(
          time: '09:30 AM',
          farmer: 'Ramesh Patil',
          village: 'Khed (2.4 km)',
          animal: 'Murrah Buffalo (Tag: MH-8842)',
          type: 'In-Clinic Checkup',
          reason: 'Post-mastitis routine milk test & teat sanitization',
          status: 'Confirmed',
          color: Brand.forest,
          icon: Icons.storefront_rounded,
          location: FarmerLocationDirectory.rameshPatil,
        ),
        _AppointmentSlot(
          time: '11:15 AM',
          farmer: 'Suresh More',
          village: 'Chakan (4.2 km)',
          animal: 'Crossbred HF Cow (Tag: MH-4019)',
          type: 'HD Video Consult',
          reason: 'Review fever subsidence & feed intake improvement',
          status: 'Ready',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.sureshMore.copyWith(
            animalSummary: 'Crossbred HF Cow (Tag: MH-4019)',
            scheduleTime: '11:15 AM',
            visitType: 'HD Video Consult',
            accentColor: const Color(0xFF2563EB),
          ),
        ),
        _AppointmentSlot(
          time: '02:30 PM',
          farmer: 'Dattatray Jadhav',
          village: 'Shirur (11.0 km)',
          animal: 'Gir Bull (Tag: MH-5021)',
          type: 'Farm Visit',
          reason: 'Stifle joint dressing change & antibiotic review',
          status: 'Scheduled',
          color: const Color(0xFFD97706),
          icon: Icons.agriculture_rounded,
          location: FarmerLocationDirectory.dattatrayJadhav.copyWith(
            animalSummary: 'Gir Bull (Tag: MH-5021)',
            scheduleTime: '02:30 PM',
            visitType: 'Farm Visit',
            accentColor: const Color(0xFFD97706),
          ),
        ),
        _AppointmentSlot(
          time: '04:45 PM',
          farmer: 'Anita Shinde',
          village: 'Khed (1.8 km)',
          animal: 'Osmanabadi Goat (Tag: MH-9921)',
          type: 'Teleconsultation',
          reason: 'Deworming dosage calculation & nutritional booster',
          status: 'Confirmed',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.anitaShinde,
        ),
      ],

      // Day 1 — Tomorrow (3 appointments)
      keyOffset(1): [
        _AppointmentSlot(
          time: '09:00 AM',
          farmer: 'Ganpat Rao',
          village: 'Manchar (8.5 km)',
          animal: 'HF Crossbred Cow (Tag: MH-MNC-3310)',
          type: 'Farm Visit',
          reason: 'Post-Milk Fever IV calcium & serum electrolyte follow-up',
          status: 'Priority',
          color: const Color(0xFFD97706),
          icon: Icons.agriculture_rounded,
          location: FarmerLocationDirectory.ganpatRao.copyWith(
            scheduleTime: '09:00 AM',
            visitType: 'Farm Visit',
            accentColor: const Color(0xFFD97706),
          ),
        ),
        _AppointmentSlot(
          time: '11:45 AM',
          farmer: 'Balasaheb Thite',
          village: 'Alandi (6.0 km)',
          animal: 'Gir Cow (Tag: MH-ALN-1028)',
          type: 'HD Video Consult',
          reason: 'Post-calving recovery check & uterine health review',
          status: 'Confirmed',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.balasahebThite.copyWith(
            scheduleTime: '11:45 AM',
            visitType: 'HD Video Consult',
            accentColor: const Color(0xFF2563EB),
          ),
        ),
        _AppointmentSlot(
          time: '03:15 PM',
          farmer: 'Vitthal Pawar',
          village: 'Rajgurunagar (5.1 km)',
          animal: 'Sahiwal Heifer (Tag: MH-RJN-7734)',
          type: 'In-Clinic Checkup',
          reason: 'Broad-spectrum deworming & coat condition reassessment',
          status: 'Confirmed',
          color: Brand.forest,
          icon: Icons.storefront_rounded,
          location: FarmerLocationDirectory.vitthalPawar.copyWith(
            scheduleTime: '03:15 PM',
            visitType: 'In-Clinic Checkup',
            accentColor: Brand.forest,
          ),
        ),
      ],

      // Day 2 (2 appointments)
      keyOffset(2): [
        _AppointmentSlot(
          time: '10:15 AM',
          farmer: 'Sunita Shinde',
          village: 'Khed (2.1 km)',
          animal: 'Osmanabadi Goat (Tag: MH-KHD-9921)',
          type: 'Farm Visit',
          reason: 'Post-bloat rumen motility auscultation & fodder guidance',
          status: 'Scheduled',
          color: const Color(0xFFD97706),
          icon: Icons.agriculture_rounded,
          location: FarmerLocationDirectory.sunitaShinde.copyWith(
            scheduleTime: '10:15 AM',
            visitType: 'Farm Visit',
            accentColor: const Color(0xFFD97706),
          ),
        ),
        _AppointmentSlot(
          time: '02:00 PM',
          farmer: 'Rajendra Patil',
          village: 'Khed (3.5 km)',
          animal: 'Crossbred HF Cow (Tag: MH-KHD-4019)',
          type: 'HD Video Consult',
          reason: 'Respiratory symptoms follow-up & temperature chart review',
          status: 'Confirmed',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.rajendraPatil.copyWith(
            scheduleTime: '02:00 PM',
            visitType: 'HD Video Consult',
            accentColor: const Color(0xFF2563EB),
          ),
        ),
      ],

      // Day 3 (2 appointments)
      keyOffset(3): [
        _AppointmentSlot(
          time: '10:00 AM',
          farmer: 'Suresh More',
          village: 'Chakan, Pune (4.2 km)',
          animal: 'Murrah Buffalo (Tag: MH-CHK-8842)',
          type: 'Farm Visit',
          reason: 'Hind leg hoof abscess re-dressing & gait evaluation',
          status: 'Scheduled',
          color: const Color(0xFFD97706),
          icon: Icons.agriculture_rounded,
          location: FarmerLocationDirectory.sureshMore.copyWith(
            scheduleTime: '10:00 AM',
            visitType: 'Farm Visit',
            accentColor: const Color(0xFFD97706),
          ),
        ),
        _AppointmentSlot(
          time: '04:00 PM',
          farmer: 'Dattatray Jadhav',
          village: 'Shirur (11.0 km)',
          animal: 'Gir Heifer (Tag: MH-SHR-5021)',
          type: 'Teleconsultation',
          reason: 'Surgical suture healing inspection via live video',
          status: 'Confirmed',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.dattatrayJadhav.copyWith(
            scheduleTime: '04:00 PM',
            visitType: 'Teleconsultation',
            accentColor: const Color(0xFF2563EB),
          ),
        ),
      ],

      // Day 4 (1 appointment)
      keyOffset(4): [
        _AppointmentSlot(
          time: '11:00 AM',
          farmer: 'Balasaheb Thite',
          village: 'Alandi (6.0 km)',
          animal: 'Gir Cow (Tag: MH-ALN-1028)',
          type: 'In-Clinic Checkup',
          reason: 'Pregnancy diagnosis & mineral supplement prescription',
          status: 'Confirmed',
          color: Brand.forest,
          icon: Icons.storefront_rounded,
          location: FarmerLocationDirectory.balasahebThite.copyWith(
            scheduleTime: '11:00 AM',
            visitType: 'In-Clinic Checkup',
            accentColor: Brand.forest,
          ),
        ),
      ],

      // Day 5 (2 appointments)
      keyOffset(5): [
        _AppointmentSlot(
          time: '09:45 AM',
          farmer: 'Ramesh Patil',
          village: 'Khed (2.4 km)',
          animal: 'Murrah Buffalo Herd (4 animals)',
          type: 'Farm Visit',
          reason: 'Scheduled FMD & HS booster vaccination visit',
          status: 'Scheduled',
          color: const Color(0xFFD97706),
          icon: Icons.agriculture_rounded,
          location: FarmerLocationDirectory.rameshPatil.copyWith(
            animalSummary: 'Murrah Buffalo Herd (4 animals)',
            scheduleTime: '09:45 AM',
            visitType: 'Farm Visit',
            accentColor: const Color(0xFFD97706),
          ),
        ),
        _AppointmentSlot(
          time: '03:30 PM',
          farmer: 'Ganpat Rao',
          village: 'Manchar (8.5 km)',
          animal: 'HF Crossbred Cow (Tag: MH-MNC-3310)',
          type: 'HD Video Consult',
          reason: 'Lactation ration calibration & milk yield follow-up',
          status: 'Confirmed',
          color: const Color(0xFF2563EB),
          icon: Icons.videocam_rounded,
          location: FarmerLocationDirectory.ganpatRao.copyWith(
            scheduleTime: '03:30 PM',
            visitType: 'HD Video Consult',
            accentColor: const Color(0xFF2563EB),
          ),
        ),
      ],
    };
  }

  String _appointmentsSectionTitle() {
    final count = _currentDayAppointments.length;
    if (_selectedDayIndex == 0) {
      return AppLanguage.tr(
        en: 'Today\'s Appointments ($count)',
        mr: 'आजच्या भेटी ($count)',
        hi: 'आज के अपॉइंटमेंट ($count)',
      );
    }
    if (_selectedDayIndex == 1) {
      return AppLanguage.tr(
        en: 'Tomorrow\'s Appointments ($count)',
        mr: 'उद्याच्या भेटी ($count)',
        hi: 'कल के अपॉइंटमेंट ($count)',
      );
    }
    final d = _selectedDate;
    final weekday = _shortWeekdays[d.weekday - 1];
    final month = _shortMonths[d.month - 1];
    return AppLanguage.tr(
      en: '$weekday, ${d.day} $month Appointments ($count)',
      mr: '$weekday, ${d.day} $month भेटी ($count)',
      hi: '$weekday, ${d.day} $month अपॉइंटमेंट ($count)',
    );
  }

  String _formatFullDate(DateTime date) {
    final weekday = _shortWeekdays[date.weekday - 1];
    final month = _shortMonths[date.month - 1];
    return '$weekday, ${date.day} $month ${date.year}';
  }

  void _selectDateIndex(int index, {bool animateScroll = false}) {
    if (index < 0 || index >= _days.length) return;
    setState(() => _selectedDayIndex = index);

    if (animateScroll && _dateScrollController.hasClients) {
      final targetOffset = (index * (_dayCardWidth + _dayCardGap) - 80.0).clamp(
        0.0,
        _dateScrollController.position.maxScrollExtent,
      );
      _dateScrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scrollDateStripBy(int dayDelta) {
    if (!_dateScrollController.hasClients) return;
    final step = dayDelta * (_dayCardWidth + _dayCardGap);
    final nextOffset = (_dateScrollController.offset + step).clamp(
      0.0,
      _dateScrollController.position.maxScrollExtent,
    );
    _dateScrollController.animateTo(
      nextOffset,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openCalendarPicker(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 180)),
      helpText: 'Select Appointment Date',
    );
    if (picked == null || !mounted) return;

    final normalized = DateTime(picked.year, picked.month, picked.day);
    final diffDays = normalized.difference(_today).inDays;
    if (diffDays < 0) return;

    // Dynamically expand strip if user picks a date beyond currently loaded days
    if (diffDays >= _days.length) {
      final extraNeeded = diffDays - _days.length + 14;
      setState(() {
        final start = _days.length;
        _days.addAll(
          List.generate(
            extraNeeded,
            (i) => _today.add(Duration(days: start + i)),
          ),
        );
      });
    }

    _selectDateIndex(diffDays, animateScroll: true);
  }

  void _openScheduleMap(BuildContext context, FarmerLocation target) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FarmerLocationMapScreen(
          location: target,
          nearbyLocations: _currentDayLocations,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final dayAppointments = _currentDayAppointments;
    final selectedMonthHeader =
        '${_fullMonths[_selectedDate.month - 1]} ${_selectedDate.year}';

    return Scaffold(
      backgroundColor: isDark ? Brand.darkBg : Brand.cream,
      appBar: AppBar(
        title: Text(
          AppLanguage.t('Clinical Schedule'),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 20,
            color: isDark ? Colors.white : Brand.forest,
          ),
        ),
        backgroundColor: isDark ? Brand.darkBg : Brand.cream,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.map_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            tooltip: 'View Scheduled Locations on Map',
            onPressed: () {
              if (dayAppointments.isNotEmpty) {
                _openScheduleMap(context, dayAppointments.first.location);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'No farm visits scheduled for ${_formatFullDate(_selectedDate)} yet.',
                    ),
                    backgroundColor: Brand.forest,
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
            ),
            tooltip: 'Schedule Appointment',
            onPressed: () => _showAddSlotDialog(context, isDark),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
        children: [
          // Subtitle
          Text(
            AppLanguage.t(
              'Appointments, calendar availability and emergency shifts',
            ),
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? Brand.darkMuted : Brand.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          // Emergency On-Call Toggle Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isEmergencyOnline
                    ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                    : (isDark ? Brand.darkBorder : Brand.border),
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isEmergencyOnline
                        ? (isDark ? Brand.darkPale : Brand.pale)
                        : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    color: _isEmergencyOnline
                        ? (isDark ? const Color(0xFF86EFAC) : Brand.green)
                        : Colors.grey,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEmergencyOnline
                            ? AppLanguage.t('Online for Livestock Emergencies')
                            : AppLanguage.tr(
                                en: 'Emergency Calls Muted',
                                mr: 'आणीबाणी कॉल म्यूट आहेत',
                                hi: 'आपातकालीन कॉल म्यूट हैं',
                              ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                      Text(
                        _isEmergencyOnline
                            ? AppLanguage.t(
                                'Available to farmers for critical 1962 referrals',
                              )
                            : AppLanguage.tr(
                                en: 'Emergency cases routed to nearest government vet',
                                mr: 'आणीबाणीची प्रकरणे जवळच्या सरकारी पशुवैद्याकडे वळवली जातात',
                                hi: 'आपातकालीन मामले नजदीकी सरकारी पशुचिकित्सक को भेजे जाते हैं',
                              ),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isEmergencyOnline,
                  activeThumbColor: Brand.green,
                  onChanged: _isSavingAvailability ? null : _setAvailability,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Month & Horizontal Calendar Navigation Bar
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _openCalendarPicker(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 17,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            selectedMonthHeader,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Brand.forest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: isDark ? Brand.darkMuted : Brand.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_selectedDayIndex != 0)
                TextButton(
                  onPressed: () => _selectDateIndex(0, animateScroll: true),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark
                        ? const Color(0xFF86EFAC)
                        : Brand.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppLanguage.t('Today'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              _calendarArrowButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous Dates',
                isDark: isDark,
                onTap: () => _scrollDateStripBy(-5),
              ),
              const SizedBox(width: 6),
              _calendarArrowButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next Dates',
                isDark: isDark,
                onTap: () => _scrollDateStripBy(5),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Smooth Horizontally Scrollable 60-Day Date Strip
          SizedBox(
            height: 84,
            child: ScrollConfiguration(
              behavior: const MaterialScrollBehavior().copyWith(
                dragDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                  PointerDeviceKind.stylus,
                },
              ),
              child: ListView.separated(
                key: const Key('vet_schedule_date_strip'),
                controller: _dateScrollController,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                itemCount: _days.length,
                separatorBuilder: (_, _) => const SizedBox(width: _dayCardGap),
                itemBuilder: (context, i) {
                  final date = _days[i];
                  final isSelected = _selectedDayIndex == i;
                  final dayName = _shortWeekdays[date.weekday - 1];
                  final monthAbbr = _shortMonths[date.month - 1];
                  final count =
                      _appointmentsByDate[_dateKey(date)]?.length ?? 0;
                  final showMonthLabel = i == 0 || date.day == 1;

                  return GestureDetector(
                    key: Key('schedule_day_$i'),
                    onTap: () => _selectDateIndex(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _dayCardWidth,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? Brand.darkPale : Brand.forest)
                            : (isDark ? Brand.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? (isDark
                                    ? const Color(0xFF86EFAC)
                                    : Brand.forest)
                              : (isDark ? Brand.darkBorder : Brand.border),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Brand.forest.withValues(alpha: 0.16),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            showMonthLabel ? '$dayName • $monthAbbr' : dayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: showMonthLabel ? 9.5 : 11,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Colors.white)
                                  : (isDark ? Brand.darkMuted : Brand.muted),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: isSelected
                                  ? (isDark
                                        ? const Color(0xFF86EFAC)
                                        : Colors.white)
                                  : (isDark ? Brand.darkText : Brand.ink),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Dot indicator showing scheduled appointments on this date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: count > 0
                                ? List.generate(
                                    count > 3 ? 3 : count,
                                    (_) => Container(
                                      width: 4.5,
                                      height: 4.5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF86EFAC)
                                            : Brand.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  )
                                : [const SizedBox(height: 4.5)],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Shift & Selected Date Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _appointmentsSectionTitle(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Shift: 09:00 AM - 06:00 PM',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ],
                ),
              ),
              if (dayAppointments.isNotEmpty) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  key: const Key('clear_day_schedule_btn'),
                  onPressed: () => _confirmClearDaySchedule(context, isDark),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 15),
                  label: const Text(
                    'Clear Day',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: BorderSide(
                      color: Colors.redAccent.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          if (dayAppointments.isEmpty)
            _buildEmptyDayCard(context, isDark)
          else
            ...dayAppointments.asMap().entries.map(
              (entry) => _buildAppointmentCard(
                context,
                entry.key,
                entry.value,
                isDark,
              ),
            ),
        ],
      ),
    );
  }

  Widget _calendarArrowButton({
    required IconData icon,
    required String tooltip,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isDark ? Brand.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? Brand.darkBorder : Brand.border,
              ),
            ),
            child: Icon(
              icon,
              size: 18,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyDayCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkPale : Brand.pale,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_rounded,
              size: 28,
              color: isDark ? const Color(0xFF86EFAC) : Brand.green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No appointments scheduled for ${_formatFullDate(_selectedDate)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This date is open for farm visits, video consultations, or clinic checkups.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Brand.darkMuted : Brand.muted,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => _showAddSlotDialog(context, isDark),
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text(
              'Schedule Appointment',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? const Color(0xFF15803D) : Brand.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    int index,
    _AppointmentSlot slot,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: isDark ? Brand.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Brand.darkBorder : Brand.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkPale : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(slot.icon, size: 18, color: slot.color),
                    const SizedBox(height: 4),
                    Text(
                      slot.time,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Brand.forest,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Appointment Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            slot.farmer,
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
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: slot.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              slot.type,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: slot.color,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      slot.animal,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: () => _openScheduleMap(context, slot.location),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 13,
                            color: slot.color,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${slot.village} • ${slot.location.landmark}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Brand.darkMuted : Brand.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      slot.reason,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Brand.darkText : Brand.ink,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Action buttons: Call + Map & Directions for every scheduled case
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (slot.type.contains('Video') ||
                            slot.type.contains('Tele'))
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ConsultationScreen(
                                    doctorName: 'Dr. Priya Sharma',
                                    animalName: slot.animal,
                                    farmerLocation: slot.location,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.videocam_rounded, size: 14),
                            label: const Text(
                              'Join Video Call',
                              style: TextStyle(fontSize: 11),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? const Color(0xFF15803D)
                                  : Brand.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _openScheduleMap(context, slot.location),
                          icon: Icon(
                            Icons.navigation_rounded,
                            size: 14,
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : Brand.green,
                          ),
                          label: Text(
                            (slot.type.contains('Video') ||
                                    slot.type.contains('Tele'))
                                ? 'Map & Directions'
                                : 'View Farm Map & Directions',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark
                                ? Colors.white
                                : Brand.forest,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.green,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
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
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: (isDark ? Brand.darkBorder : Brand.border).withValues(
              alpha: 0.7,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Brand.darkBg : Brand.cream,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: slot.status == 'Completed'
                                ? Brand.green
                                : (slot.status == 'Priority'
                                      ? Colors.redAccent
                                      : slot.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            slot.status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Brand.darkMuted : Brand.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              TextButton.icon(
                key: Key('edit_appointment_$index'),
                onPressed: () =>
                    _showEditAppointmentDialog(context, index, slot, isDark),
                icon: const Icon(Icons.edit_outlined, size: 14),
                label: const Text(
                  'Edit',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? const Color(0xFF86EFAC)
                      : Brand.forest,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 2),
              TextButton.icon(
                key: Key('delete_appointment_$index'),
                onPressed: () =>
                    _confirmDeleteAppointment(context, index, slot, isDark),
                icon: const Icon(Icons.delete_outline_rounded, size: 14),
                label: const Text(
                  'Delete',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSlotDialog(BuildContext context, bool isDark) async {
    final result = await showDialog<_AppointmentDialogResult>(
      context: context,
      builder: (ctx) => _ScheduleAppointmentDialog(
        initialDate: _selectedDate,
        firstDate: _today,
        isDark: isDark,
        formatFullDate: _formatFullDate,
      ),
    );

    if (result == null || result.isDelete || !context.mounted) return;
    _saveAppointmentResult(
      context: context,
      result: result,
      editingIndex: null,
      originalDate: null,
    );
  }

  Future<void> _showEditAppointmentDialog(
    BuildContext context,
    int index,
    _AppointmentSlot slot,
    bool isDark,
  ) async {
    final originalDate = _selectedDate;
    final result = await showDialog<_AppointmentDialogResult>(
      context: context,
      builder: (ctx) => _ScheduleAppointmentDialog(
        initialDate: originalDate,
        firstDate: _today,
        isDark: isDark,
        formatFullDate: _formatFullDate,
        existingSlot: slot,
      ),
    );

    if (result == null || !mounted) return;

    if (result.isDelete) {
      if (!context.mounted) return;
      await _confirmDeleteAppointment(context, index, slot, isDark);
      return;
    }

    if (!context.mounted) return;
    _saveAppointmentResult(
      context: context,
      result: result,
      editingIndex: index,
      originalDate: originalDate,
    );
  }

  void _saveAppointmentResult({
    required BuildContext context,
    required _AppointmentDialogResult result,
    required int? editingIndex,
    required DateTime? originalDate,
  }) {
    final visual = _slotVisualForType(result.type);
    final location = FarmerLocationDirectory.resolve(
      farmerName: result.farmer,
      village: result.village.isEmpty ? null : result.village,
      animalSummary: result.animal,
      scheduleTime: result.time,
      visitType: result.type,
      accentColor: visual.color,
    );

    final updatedSlot = _AppointmentSlot(
      time: result.time,
      farmer: result.farmer,
      village: result.village.isEmpty ? location.village : result.village,
      animal: result.animal,
      type: result.type,
      reason: result.reason,
      status: result.status,
      color: visual.color,
      icon: visual.icon,
      location: location,
    );

    final targetKey = _dateKey(result.date);
    final diffDays = result.date.difference(_today).inDays;

    setState(() {
      if (diffDays >= _days.length) {
        final extra = diffDays - _days.length + 14;
        final start = _days.length;
        _days.addAll(
          List.generate(extra, (i) => _today.add(Duration(days: start + i))),
        );
      }

      if (editingIndex != null && originalDate != null) {
        final oldKey = _dateKey(originalDate);
        if (oldKey == targetKey) {
          final list = List<_AppointmentSlot>.from(
            _appointmentsByDate[oldKey] ?? const [],
          );
          if (editingIndex >= 0 && editingIndex < list.length) {
            list[editingIndex] = updatedSlot;
          } else {
            list.add(updatedSlot);
          }
          _appointmentsByDate[oldKey] = list;
        } else {
          // Rescheduled to another date: remove from old date, add to new date
          final oldList = List<_AppointmentSlot>.from(
            _appointmentsByDate[oldKey] ?? const [],
          );
          if (editingIndex >= 0 && editingIndex < oldList.length) {
            oldList.removeAt(editingIndex);
          }
          _appointmentsByDate[oldKey] = oldList;

          final newList = List<_AppointmentSlot>.from(
            _appointmentsByDate[targetKey] ?? const [],
          )..add(updatedSlot);
          _appointmentsByDate[targetKey] = newList;
        }
      } else {
        final list = List<_AppointmentSlot>.from(
          _appointmentsByDate[targetKey] ?? const [],
        )..add(updatedSlot);
        _appointmentsByDate[targetKey] = list;
      }

      if (diffDays >= 0 && diffDays < _days.length) {
        _selectedDayIndex = diffDays;
      }
    });

    if (diffDays >= 0 && diffDays < _days.length) {
      _selectDateIndex(diffDays, animateScroll: true);
    }

    final isEdit = editingIndex != null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEdit
              ? 'Updated appointment for ${result.farmer} (${_formatFullDate(result.date)} • ${result.time}).'
              : 'Appointment scheduled for ${result.farmer} on ${_formatFullDate(result.date)} at ${result.time}.',
        ),
        backgroundColor: Brand.forest,
      ),
    );
  }

  Future<void> _confirmDeleteAppointment(
    BuildContext context,
    int index,
    _AppointmentSlot slot,
    bool isDark,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Delete Appointment?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Remove ${slot.farmer}\'s ${slot.type} for ${slot.animal} at ${slot.time} on ${_formatFullDate(_selectedDate)}?',
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: isDark ? Brand.darkText : Brand.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final key = _dateKey(_selectedDate);
    final list = List<_AppointmentSlot>.from(
      _appointmentsByDate[key] ?? const [],
    );
    if (index < 0 || index >= list.length) return;

    final removed = list.removeAt(index);
    setState(() {
      _appointmentsByDate[key] = list;
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Deleted appointment for ${removed.farmer} (${removed.time}).',
        ),
        backgroundColor: Brand.forest,
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFF86EFAC),
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final restored = List<_AppointmentSlot>.from(
                _appointmentsByDate[key] ?? const [],
              );
              final insertIdx = index.clamp(0, restored.length);
              restored.insert(insertIdx, removed);
              _appointmentsByDate[key] = restored;
            });
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearDaySchedule(
    BuildContext context,
    bool isDark,
  ) async {
    final key = _dateKey(_selectedDate);
    final existing = List<_AppointmentSlot>.from(
      _appointmentsByDate[key] ?? const [],
    );
    if (existing.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Brand.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Clear Day Schedule?',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Delete all ${existing.length} scheduled appointments for ${_formatFullDate(_selectedDate)}?',
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: isDark ? Brand.darkText : Brand.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _appointmentsByDate[key] = [];
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cleared schedule for ${_formatFullDate(_selectedDate)}.',
        ),
        backgroundColor: Brand.forest,
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFF86EFAC),
          onPressed: () {
            if (!mounted) return;
            setState(() {
              _appointmentsByDate[key] = existing;
            });
          },
        ),
      ),
    );
  }

  ({Color color, IconData icon}) _slotVisualForType(String type) {
    if (type.contains('Video') || type.contains('Tele')) {
      return (color: const Color(0xFF2563EB), icon: Icons.videocam_rounded);
    }
    if (type.contains('Farm')) {
      return (color: const Color(0xFFD97706), icon: Icons.agriculture_rounded);
    }
    return (color: Brand.forest, icon: Icons.storefront_rounded);
  }
}

class _AppointmentDialogResult {
  const _AppointmentDialogResult({
    required this.date,
    required this.farmer,
    required this.village,
    required this.animal,
    required this.time,
    required this.reason,
    required this.type,
    required this.status,
  }) : isDelete = false;

  const _AppointmentDialogResult.delete(this.date)
    : farmer = '',
      village = '',
      animal = '',
      time = '',
      reason = '',
      type = '',
      status = '',
      isDelete = true;

  final DateTime date;
  final String farmer, village, animal, time, reason, type, status;
  final bool isDelete;
}

class _ScheduleAppointmentDialog extends StatefulWidget {
  const _ScheduleAppointmentDialog({
    required this.initialDate,
    required this.firstDate,
    required this.isDark,
    required this.formatFullDate,
    this.existingSlot,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final bool isDark;
  final String Function(DateTime) formatFullDate;
  final _AppointmentSlot? existingSlot;

  @override
  State<_ScheduleAppointmentDialog> createState() =>
      _ScheduleAppointmentDialogState();
}

class _ScheduleAppointmentDialogState
    extends State<_ScheduleAppointmentDialog> {
  late final TextEditingController _farmerController;
  late final TextEditingController _animalController;
  late final TextEditingController _villageController;
  late final TextEditingController _timeController;
  late final TextEditingController _reasonController;

  late DateTime _dialogDate;
  late String _selectedType;
  late String _selectedStatus;

  bool get _isEditing => widget.existingSlot != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSlot;
    _dialogDate = widget.initialDate;
    _farmerController = TextEditingController(text: existing?.farmer ?? '');
    _animalController = TextEditingController(text: existing?.animal ?? '');
    _villageController = TextEditingController(text: existing?.village ?? '');
    _timeController = TextEditingController(text: existing?.time ?? '10:30 AM');
    _reasonController = TextEditingController(text: existing?.reason ?? '');
    _selectedType = existing?.type ?? 'Farm Visit';
    _selectedStatus = existing?.status ?? 'Scheduled';
  }

  @override
  void dispose() {
    _farmerController.dispose();
    _animalController.dispose();
    _villageController.dispose();
    _timeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return AlertDialog(
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        _isEditing ? 'Update Appointment' : 'Schedule Appointment',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: isDark ? Colors.white : Brand.forest,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dialogDate,
                  firstDate: widget.firstDate,
                  lastDate: widget.firstDate.add(const Duration(days: 180)),
                );
                if (picked != null && mounted) {
                  setState(() {
                    _dialogDate = DateTime(
                      picked.year,
                      picked.month,
                      picked.day,
                    );
                  });
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Brand.darkCard : Brand.pale,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? Brand.darkBorder
                        : Brand.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Date: ${widget.formatFullDate(_dialogDate)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Brand.forest,
                        ),
                      ),
                    ),
                    Text(
                      _isEditing ? 'Reschedule' : 'Change',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('schedule_farmer_field'),
              controller: _farmerController,
              decoration: InputDecoration(
                labelText: 'Farmer Name (e.g. Ramesh Patil)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('schedule_animal_field'),
              controller: _animalController,
              decoration: InputDecoration(
                labelText: 'Animal & Tag (e.g. Gir Cow • MH-4019)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('schedule_village_field'),
              controller: _villageController,
              decoration: InputDecoration(
                labelText: 'Village / Location (e.g. Khed (2.4 km))',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('schedule_time_field'),
              controller: _timeController,
              decoration: InputDecoration(
                labelText: 'Time Slot (e.g. 10:30 AM)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.access_time_rounded, size: 18),
                  onPressed: () async {
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 10, minute: 30),
                    );
                    if (pickedTime != null && context.mounted) {
                      setState(() {
                        _timeController.text = pickedTime.format(context);
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('schedule_reason_field'),
              controller: _reasonController,
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                labelText: 'Visit Purpose / Clinical Notes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Consultation Type',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Brand.forest,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  const [
                    'Farm Visit',
                    'HD Video Consult',
                    'In-Clinic Checkup',
                    'Teleconsultation',
                  ].map((type) {
                    final isSelected = _selectedType == type;
                    return ChoiceChip(
                      label: Text(type, style: const TextStyle(fontSize: 11)),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedType = type),
                      selectedColor: isDark ? Brand.darkPale : Brand.forest,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? (isDark ? const Color(0xFF86EFAC) : Colors.white)
                            : (isDark ? Brand.darkText : Brand.ink),
                      ),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 12),
              Text(
                'Appointment Status',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Brand.forest,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children:
                    const [
                      'Confirmed',
                      'Scheduled',
                      'Ready',
                      'Priority',
                      'Completed',
                    ].map((status) {
                      final isSelected = _selectedStatus == status;
                      return ChoiceChip(
                        label: Text(
                          status,
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = status),
                        selectedColor: isDark ? Brand.darkPale : Brand.green,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? (isDark
                                    ? const Color(0xFF86EFAC)
                                    : Colors.white)
                              : (isDark ? Brand.darkText : Brand.ink),
                        ),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_isEditing)
          TextButton.icon(
            onPressed: () => Navigator.pop(
              context,
              _AppointmentDialogResult.delete(_dialogDate),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            label: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final farmer = _farmerController.text.trim().isEmpty
                ? 'Ramesh Patil'
                : _farmerController.text.trim();
            final animal = _animalController.text.trim().isEmpty
                ? 'Crossbred Cow (Tag: MH-KHD-2026)'
                : _animalController.text.trim();
            final village = _villageController.text.trim();
            final time = _timeController.text.trim().isEmpty
                ? '10:30 AM'
                : _timeController.text.trim();
            final reason = _reasonController.text.trim().isEmpty
                ? 'Scheduled veterinary examination & follow-up'
                : _reasonController.text.trim();

            Navigator.pop(
              context,
              _AppointmentDialogResult(
                date: _dialogDate,
                farmer: farmer,
                village: village,
                animal: animal,
                time: time,
                reason: reason,
                type: _selectedType,
                status: _selectedStatus,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Brand.green,
            foregroundColor: Colors.white,
          ),
          child: Text(_isEditing ? 'Update Appointment' : 'Save Appointment'),
        ),
      ],
    );
  }
}

class _AppointmentSlot {
  const _AppointmentSlot({
    required this.time,
    required this.farmer,
    required this.village,
    required this.animal,
    required this.type,
    required this.reason,
    required this.status,
    required this.color,
    required this.icon,
    required this.location,
  });

  final String time, farmer, village, animal, type, reason, status;
  final Color color;
  final IconData icon;
  final FarmerLocation location;
}
