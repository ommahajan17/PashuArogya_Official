import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_daily_care_model.dart';
import '../../Model/goshala/goshala_shelter_care_model.dart';
import '../../Model/goshala/goshala_store_model.dart';
import '../../Model/vet/vet_chat_models.dart';
import '../health/health_screen.dart';
import '../preventive/nutrition_guidance_screen.dart';
import '../preventive/preventive_screen.dart';
import 'goshala_supply_store_screen.dart';

/// Goshala Tab 2 — Care: Health check, doctor-arranged active treatments,
/// date-wise daily shelter care checklist (add/remove, color-coded status),
/// and nutrition.
class GoshalaCareScreen extends StatefulWidget {
  const GoshalaCareScreen({
    required this.state,
    this.onNavigate,
    this.onBack,
    super.key,
  });

  final AppState state;
  final ValueChanged<int>? onNavigate;
  final VoidCallback? onBack;

  @override
  State<GoshalaCareScreen> createState() => _GoshalaCareScreenState();
}

class _GoshalaCareScreenState extends State<GoshalaCareScreen> {
  final AnimalsController _animalsController = AnimalsController();
  final GoshalaShelterCareRepository _careRepo =
      GoshalaShelterCareRepository.instance;
  final GoshalaDailyCareRepository _dailyRepo =
      GoshalaDailyCareRepository.instance;
  final VetChatService _vetChat = VetChatService.instance;
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = GoshalaShelterCareRepository.dateOnly(DateTime.now());
    _animalsController.addListener(_onUpdated);
    _careRepo.addListener(_onUpdated);
    _dailyRepo.addListener(_onUpdated);
    _vetChat.addListener(_onUpdated);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onUpdated);
    _careRepo.removeListener(_onUpdated);
    _dailyRepo.removeListener(_onUpdated);
    _vetChat.removeListener(_onUpdated);
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  Animal? get _defaultNutritionAnimal {
    final animals = _animalsController.animals;
    if (animals.isNotEmpty) return animals.first;
    return null;
  }

  static const List<String> _monthShort = [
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

  String _shortDayMonth(DateTime date) =>
      '${date.day} ${_monthShort[date.month - 1]}';

  String _formatDateLabel(DateTime date) {
    final today = GoshalaShelterCareRepository.dateOnly(DateTime.now());
    final datePart = '${_shortDayMonth(date)} ${date.year}';
    if (GoshalaShelterCareRepository.isSameDay(date, today)) {
      return 'Today, $datePart';
    }
    if (GoshalaShelterCareRepository.isSameDay(
      date,
      today.subtract(const Duration(days: 1)),
    )) {
      return 'Yesterday, $datePart';
    }
    if (GoshalaShelterCareRepository.isSameDay(
      date,
      today.add(const Duration(days: 1)),
    )) {
      return 'Tomorrow, $datePart';
    }
    return datePart;
  }

  String _formatDateSubtitle(DateTime selected, DateTime today) {
    final diff = selected.difference(today).inDays;
    if (diff == 0) return 'Daily treatments & shelter checklist';
    if (diff == -1) return '1 day ago • Past care record';
    if (diff < -1) return '${-diff} days ago • Past care record';
    if (diff == 1) return '1 day ahead • Scheduled care plan';
    return 'In $diff days • Scheduled care plan';
  }

  Future<void> _pickCalendarDate() async {
    final today = GoshalaShelterCareRepository.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = GoshalaShelterCareRepository.dateOnly(picked);
      });
    }
  }

  void _showCompactSnack(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        action: (actionLabel != null && onAction != null)
            ? SnackBarAction(
                label: actionLabel,
                textColor: const Color(0xFF86EFAC),
                onPressed: onAction,
              )
            : null,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        backgroundColor: Brand.forest,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openAddChecklistSheet(bool isDark) {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    String selectedIcon = 'fodder';
    String? validationError;

    const iconOptions = [
      ('fodder', 'Fodder', Icons.grass_rounded),
      ('cleaning', 'Cleaning', Icons.cleaning_services_rounded),
      ('medical', 'Medical', Icons.healing_rounded),
      ('nutrition', 'Nutrition', Icons.restaurant_rounded),
      ('water', 'Water', Icons.water_drop_rounded),
      ('checklist', 'General', Icons.checklist_rounded),
    ];

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final titleColor = isDark ? Colors.white : Brand.forest;
            final muted = isDark ? Brand.darkMuted : Brand.muted;
            final border = isDark ? Brand.darkBorder : Brand.border;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                12,
                18,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Text(
                      'Add Daily Checklist Task',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Added tasks appear daily in your shelter care checklist.',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('add_checklist_title_field'),
                      controller: titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Task Title *',
                        hintText: 'e.g. Evening Water Trough Scrub',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('add_checklist_subtitle_field'),
                      controller: subtitleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: isDark ? Colors.white : Brand.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Time & Shed Details',
                        hintText: 'e.g. 4:30 PM • Shed A & Calf Pen',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Category Icon',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: iconOptions.map((opt) {
                        final active = selectedIcon == opt.$1;
                        return ChoiceChip(
                          selected: active,
                          onSelected: (_) =>
                              setSheetState(() => selectedIcon = opt.$1),
                          avatar: Icon(
                            opt.$3,
                            size: 16,
                            color: active ? Colors.white : Brand.green,
                          ),
                          label: Text(
                            opt.$2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : titleColor,
                            ),
                          ),
                          selectedColor: Brand.forest,
                          backgroundColor: isDark ? Brand.darkCard : Brand.cream,
                        );
                      }).toList(),
                    ),
                    if (validationError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        validationError!,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('confirm_add_checklist_btn'),
                        onPressed: () async {
                          final trimmedTitle = titleCtrl.text.trim();
                          if (trimmedTitle.isEmpty) {
                            setSheetState(
                              () => validationError = 'Please enter a task title.',
                            );
                            return;
                          }
                          final subtitle = subtitleCtrl.text.trim();
                          Navigator.pop(sheetCtx);
                          await _careRepo.addChecklistItem(
                            title: trimmedTitle,
                            subtitle: subtitle,
                            iconKey: selectedIcon,
                          );
                          if (!mounted) return;
                          _showCompactSnack(
                            'Added "$trimmedTitle" to daily checklist',
                          );
                        },
                        icon: const Icon(Icons.add_task_rounded, size: 18),
                        label: const Text(
                          'Add to Daily Checklist',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Brand.forest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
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
      },
    ).whenComplete(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        titleCtrl.dispose();
        subtitleCtrl.dispose();
      });
    });
  }

  Future<void> _removeChecklistItem(ShelterChecklistItem task) async {
    final removed = await _careRepo.removeChecklistItem(task.id);
    if (removed == null || !mounted) return;
    _showCompactSnack(
      'Removed "${removed.$1.title}"',
      actionLabel: 'Undo',
      onAction: () => _careRepo.restoreChecklistItem(removed.$1, removed.$2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : Brand.border;
    final titleColor = isDark ? Colors.white : Brand.forest;
    final muted = isDark ? Brand.darkMuted : Brand.muted;

    final checklistItems = _careRepo.checklistItems;
    final completedCount = _careRepo.completedChecklistCount(_selectedDate);
    final pendingChecklistCount =
        (checklistItems.length - completedCount).clamp(0, checklistItems.length);
    final progress = checklistItems.isEmpty
        ? 0.0
        : (completedCount / checklistItems.length).clamp(0.0, 1.0);

    final activeTreatments =
        _careRepo.getDoctorArrangedTreatments(_selectedDate);
    final animalsCount = _animalsController.animals.length;
    final isPast = GoshalaShelterCareRepository.isPastDate(_selectedDate);
    final today = GoshalaShelterCareRepository.dateOnly(DateTime.now());
    final isToday = GoshalaShelterCareRepository.isSameDay(_selectedDate, today);

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back_rounded, color: titleColor),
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
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLanguage.t('Animal Care'),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: titleColor,
                ),
              ),
              Text(
                'Health check, treatment, daily care & nutrition',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // Summary Care Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF0F291E), Color(0xFF143528)]
                      : const [Brand.forest, Brand.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Shelter Care Readiness',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$animalsCount animals tracked • ${activeTreatments.length} active vet plans',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isToday
                              ? 'Daily Care Progress'
                              : 'Care Progress • ${_shortDayMonth(_selectedDate)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$completedCount / ${checklistItems.length} completed',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF86EFAC),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 4 Care Pillars (2x2 Grid)
            Text(
              'Care & Clinical Services',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _CareActionTile(
                    icon: Icons.health_and_safety_rounded,
                    title: 'Health Check',
                    subtitle: 'AI symptom scan & triage',
                    accentColor: const Color(0xFF15803D),
                    cardBg: cardBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HealthScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CareActionTile(
                    icon: Icons.vaccines_rounded,
                    title: 'Care & Vaccines',
                    subtitle: 'Preventive care & doses',
                    accentColor: const Color(0xFF0284C7),
                    cardBg: cardBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PreventiveCareScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _CareActionTile(
                    icon: Icons.eco_rounded,
                    title: 'Nutrition & Fodder',
                    subtitle: 'ICAR ration & mineral plan',
                    accentColor: const Color(0xFFD97706),
                    cardBg: cardBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    onTap: () {
                      final animal = _defaultNutritionAnimal;
                      if (animal == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Add a shelter animal first to view nutrition guidance.',
                            ),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NutritionGuidanceScreen(
                            animal: animal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CareActionTile(
                    icon: Icons.local_pharmacy_rounded,
                    title: 'Medical Supplies',
                    subtitle: 'Order medicines & tonics',
                    accentColor: const Color(0xFF7C3AED),
                    cardBg: cardBg,
                    border: border,
                    titleColor: titleColor,
                    muted: muted,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GoshalaSupplyStoreScreen(
                            mode: GoshalaStoreMode.medicines,
                            state: widget.state,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Daily Date Switcher Bar (updates Active Treatments & Checklist daily)
            Container(
              key: const Key('care_date_switcher'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('care_prev_day_btn'),
                    tooltip: 'Previous Day',
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.subtract(
                          const Duration(days: 1),
                        );
                      });
                    },
                    icon: Icon(Icons.chevron_left_rounded, color: titleColor),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: _pickCalendarDate,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_month_outlined,
                                  size: 14,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : Brand.green,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    _formatDateLabel(_selectedDate),
                                    key: const Key('care_selected_date_label'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              _formatDateSubtitle(_selectedDate, today),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('care_next_day_btn'),
                    tooltip: 'Next Day',
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.add(
                          const Duration(days: 1),
                        );
                      });
                    },
                    icon: Icon(Icons.chevron_right_rounded, color: titleColor),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Active Treatments Section (Arranged per Veterinary Doctor order)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Active Treatments',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Brand.green.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 13,
                        color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Vet Doctor Order',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color:
                              isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...List.generate(activeTreatments.length, (idx) {
              final item = activeTreatments[idx];
              final isDone = item.doseLoggedForDate;
              final isMissed = !isDone && isPast;

              final Color tileBg;
              final Color tileBorder;
              final Color statusBg;
              final Color statusText;
              final String statusLabel;

              if (isDone) {
                tileBg = isDark
                    ? const Color(0xFF064E3B).withValues(alpha: 0.34)
                    : const Color(0xFFECFDF5);
                tileBorder = Brand.green.withValues(alpha: 0.45);
                statusBg = Brand.green.withValues(alpha: isDark ? 0.28 : 0.16);
                statusText =
                    isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D);
                statusLabel = 'Dose Logged';
              } else if (isMissed) {
                tileBg = isDark
                    ? const Color(0xFF7F1D1D).withValues(alpha: 0.28)
                    : const Color(0xFFFEF2F2);
                tileBorder = const Color(0xFFEF4444).withValues(alpha: 0.45);
                statusBg = const Color(0xFFEF4444).withValues(alpha: 0.15);
                statusText =
                    isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626);
                statusLabel = 'Missed';
              } else {
                tileBg = isDark
                    ? const Color(0xFF78350F).withValues(alpha: 0.26)
                    : const Color(0xFFFFFBEB);
                tileBorder = const Color(0xFFF59E0B).withValues(alpha: 0.5);
                statusBg = const Color(0xFFF59E0B).withValues(alpha: 0.18);
                statusText =
                    isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309);
                final dayDiff = _selectedDate.difference(today).inDays;
                statusLabel = isToday
                    ? 'Due Today'
                    : (dayDiff == 1
                        ? 'Due Tomorrow'
                        : 'Due ${_shortDayMonth(_selectedDate)}');
              }

              return Container(
                key: Key('active_treatment_card_${item.id}'),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tileBorder, width: 1.15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusText.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '#${idx + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: statusText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.animalName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: statusText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.medical_information_outlined,
                          size: 13.5,
                          color: isDark ? const Color(0xFF86EFAC) : Brand.forest,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Prescribed by ${item.doctorName} • ${item.priorityLabel}',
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
                    const SizedBox(height: 5),
                    Text(
                      '${item.condition} • ${item.regimen}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? const Color(0xFFE2E8F0) : Brand.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 14, color: muted),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            item.schedule,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: muted),
                          ),
                        ),
                        TextButton(
                          key: Key('active_treatment_toggle_${item.id}'),
                          onPressed: () async {
                            await _careRepo.toggleTreatmentDoseForDate(
                              item,
                              _selectedDate,
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            isDone ? 'Undo' : 'Mark Dose Given',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: statusText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            // Daily Shelter Care Checklist Header with + Add Task
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Shelter Care Checklist',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          _StatusLegendDot(
                            color: Brand.green,
                            label: 'Completed ($completedCount)',
                            textColor: muted,
                          ),
                          _StatusLegendDot(
                            color: isPast
                                ? const Color(0xFFEF4444)
                                : const Color(0xFFD97706),
                            label: isPast
                                ? 'Missed ($pendingChecklistCount)'
                                : 'Pending ($pendingChecklistCount)',
                            textColor: muted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  key: const Key('shelter_checklist_add_btn'),
                  onPressed: () => _openAddChecklistSheet(isDark),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(
                    'Add Task',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Brand.green : Brand.forest,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (checklistItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    Icon(Icons.playlist_add_check_rounded, color: muted, size: 32),
                    const SizedBox(height: 6),
                    Text(
                      'No tasks in daily checklist yet',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tap "Add Task" above to add your daily shelter routine.',
                      style: TextStyle(fontSize: 11.5, color: muted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...checklistItems.map((task) {
                final completed =
                    _careRepo.isChecklistItemCompleted(task.id, _selectedDate);
                final isMissed = !completed && isPast;

                final Color itemBg;
                final Color itemBorder;
                final Color accent;
                final String badgeText;

                if (completed) {
                  itemBg = isDark
                      ? const Color(0xFF064E3B).withValues(alpha: 0.34)
                      : const Color(0xFFECFDF5);
                  itemBorder = Brand.green.withValues(alpha: 0.45);
                  accent = isDark
                      ? const Color(0xFF4ADE80)
                      : const Color(0xFF15803D);
                  badgeText = 'Completed';
                } else if (isMissed) {
                  itemBg = isDark
                      ? const Color(0xFF7F1D1D).withValues(alpha: 0.28)
                      : const Color(0xFFFEF2F2);
                  itemBorder = const Color(0xFFEF4444).withValues(alpha: 0.45);
                  accent = isDark
                      ? const Color(0xFFFCA5A5)
                      : const Color(0xFFDC2626);
                  badgeText = 'Missed';
                } else {
                  itemBg = isDark
                      ? const Color(0xFF78350F).withValues(alpha: 0.26)
                      : const Color(0xFFFFFBEB);
                  itemBorder = const Color(0xFFF59E0B).withValues(alpha: 0.48);
                  accent = isDark
                      ? const Color(0xFFFDE68A)
                      : const Color(0xFFB45309);
                  badgeText = isToday
                      ? 'Pending'
                      : 'Scheduled • ${_shortDayMonth(_selectedDate)}';
                }

                return Container(
                  key: Key('shelter_checklist_tile_${task.id}'),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: itemBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: itemBorder, width: 1.15),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _careRepo.toggleChecklistItem(
                      task.id,
                      _selectedDate,
                      !completed,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(task.icon, size: 20, color: accent),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        task.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: titleColor,
                                          decoration: completed
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  task.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11.5, color: muted),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            key: Key('shelter_checklist_check_${task.id}'),
                            value: completed,
                            activeColor: Brand.green,
                            checkColor: Colors.white,
                            side: BorderSide(color: accent, width: 1.6),
                            onChanged: (val) => _careRepo.toggleChecklistItem(
                              task.id,
                              _selectedDate,
                              val ?? false,
                            ),
                          ),
                          IconButton(
                            key: Key('shelter_checklist_remove_${task.id}'),
                            tooltip: 'Remove task',
                            onPressed: () => _removeChecklistItem(task),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFDC2626),
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _StatusLegendDot extends StatelessWidget {
  const _StatusLegendDot({
    required this.color,
    required this.label,
    required this.textColor,
  });

  final Color color;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _CareActionTile extends StatelessWidget {
  const _CareActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.cardBg,
    required this.border,
    required this.titleColor,
    required this.muted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color cardBg;
  final Color border;
  final Color titleColor;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: muted, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
