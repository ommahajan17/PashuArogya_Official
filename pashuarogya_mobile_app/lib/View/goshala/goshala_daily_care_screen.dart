import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/app/app_state.dart';
import '../../Model/app/brand.dart';
import '../../Model/goshala/goshala_daily_care_model.dart';
import '../../Services/backend_api_client.dart';

/// Shared date formatter matching Image 2 ("Today, 12 Jan 2024" / "11 Jan 2024").
String _formatCareDateLabel(DateTime dt) {
  const months = [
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
  final now = DateTime.now();
  final datePart =
      '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  if (GoshalaDailyCareRepository.isSameDay(dt, now)) {
    return 'Today, $datePart';
  }
  if (GoshalaDailyCareRepository.isSameDay(
    dt,
    now.subtract(const Duration(days: 1)),
  )) {
    return 'Yesterday, $datePart';
  }
  return datePart;
}

/// Goshala Daily Care Hub Screen (opened from Home Quick Actions -> "Daily Care"):
/// - Lists every animal in the Goshala with date-wise color-coded care status
///   (Green = Completed, Amber = Pending, Red = Missed).
/// - Tap any animal -> opens [GoshalaAnimalDailyCareScreen] (Image 2 UI).
/// - Supports Multi-Select mode so the Goshala owner can select multiple animals
///   and update their daily care & treatment logs in ONE single click.
class GoshalaDailyCareHubScreen extends StatefulWidget {
  const GoshalaDailyCareHubScreen({this.state, super.key});
  final AppState? state;

  @override
  State<GoshalaDailyCareHubScreen> createState() =>
      _GoshalaDailyCareHubScreenState();
}

class _GoshalaDailyCareHubScreenState extends State<GoshalaDailyCareHubScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final AnimalsController _animalsController = AnimalsController();
  final GoshalaDailyCareRepository _careRepo =
      GoshalaDailyCareRepository.instance;

  DateTime _selectedDate = GoshalaDailyCareRepository.dateOnly(DateTime.now());
  bool _multiSelectMode = false;
  final Set<String> _selectedAnimalIds = {};

  @override
  void initState() {
    super.initState();
    _ensureShelterAnimalsPresent();
    _animalsController.addListener(_onUpdated);
    _careRepo.addListener(_onUpdated);
  }

  @override
  void dispose() {
    _animalsController.removeListener(_onUpdated);
    _careRepo.removeListener(_onUpdated);
    super.dispose();
  }

  void _onUpdated() {
    if (mounted) setState(() {});
  }

  void _ensureShelterAnimalsPresent() {
    // Disabled: animals must come from the authoritative backend only.
  }

  void _shiftDate(int deltaDays) {
    final next = _selectedDate.add(Duration(days: deltaDays));
    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    if (next.isAfter(today)) return;
    setState(() => _selectedDate = next);
  }

  Future<void> _pickDate() async {
    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 1),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(
        () => _selectedDate = GoshalaDailyCareRepository.dateOnly(picked),
      );
    }
  }

  void _toggleAnimalSelection(String id) {
    setState(() {
      if (_selectedAnimalIds.contains(id)) {
        _selectedAnimalIds.remove(id);
      } else {
        _selectedAnimalIds.add(id);
      }
    });
  }

  Future<void> _openBulkUpdateSheet(
    List<Animal> selectedAnimals,
    bool isDark,
  ) async {
    final applied = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BulkDailyCareUpdateSheet(
        animals: selectedAnimals,
        date: _selectedDate,
        isDark: isDark,
      ),
    );

    if (applied == true && mounted) {
      final count = selectedAnimals.length;
      setState(() {
        _multiSelectMode = false;
        _selectedAnimalIds.clear();
      });
      _messengerKey.currentState?.hideCurrentSnackBar();
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(
            'Daily care updated for $count animals at once.',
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Brand.isDark(context);
    final bg = isDark ? Brand.darkBg : Brand.cream;
    final cardBg = isDark ? Brand.darkCard : Colors.white;
    final border = isDark ? Brand.darkBorder : const Color(0xFFE6ECE7);
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final muted = isDark ? Brand.darkMuted : const Color(0xFF4B5563);

    final animals = _animalsController.animals;
    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    final canGoForward = _selectedDate.isBefore(today);

    int doneAnimals = 0;
    int pendingAnimals = 0;
    int missedAnimals = 0;
    for (final a in animals) {
      final s = _careRepo.getDaySummary(a, _selectedDate);
      if (s.hasMissed) {
        missedAnimals++;
      } else if (s.isFullyCompleted) {
        doneAnimals++;
      } else {
        pendingAnimals++;
      }
    }

    final selectedAnimals = animals
        .where((a) => _selectedAnimalIds.contains(a.id))
        .toList();

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? Colors.white : Brand.forest,
            ),
          ),
          title: Text(
            'Daily Care',
            style: TextStyle(
              fontSize: 19.5,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          actions: [
            TextButton.icon(
              key: const Key('daily_care_multi_select_btn'),
              onPressed: () {
                setState(() {
                  _multiSelectMode = !_multiSelectMode;
                  if (!_multiSelectMode) {
                    _selectedAnimalIds.clear();
                  }
                });
              },
              icon: Icon(
                _multiSelectMode
                    ? Icons.close_rounded
                    : Icons.checklist_rtl_rounded,
                size: 18,
              ),
              label: Text(
                _multiSelectMode ? 'Cancel' : 'Multi-Select',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // Date Selector Pill matching Image 2 style
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: _DateStepperPill(
                  label: _formatCareDateLabel(_selectedDate),
                  canGoNext: canGoForward,
                  isDark: isDark,
                  border: border,
                  titleColor: titleColor,
                  onPrev: () => _shiftDate(-1),
                  onNext: () => _shiftDate(1),
                  onTapDate: _pickDate,
                ),
              ),

              // Herd Daily Summary Strip (Completed / Pending / Missed)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _CareSummaryChip(
                        label: 'Completed',
                        count: doneAnimals,
                        color: const Color(0xFF15803D),
                        bgColor: isDark
                            ? const Color(0xFF102A1E)
                            : const Color(0xFFEAFBF0),
                        borderColor: isDark
                            ? const Color(0xFF166534)
                            : const Color(0xFFBBF7D0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CareSummaryChip(
                        label: 'Pending',
                        count: pendingAnimals,
                        color: const Color(0xFFD97706),
                        bgColor: isDark
                            ? const Color(0xFF2D210E)
                            : const Color(0xFFFFF8E6),
                        borderColor: isDark
                            ? const Color(0xFFB45309)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CareSummaryChip(
                        label: 'Missed',
                        count: missedAnimals,
                        color: const Color(0xFFDC2626),
                        bgColor: isDark
                            ? const Color(0xFF331619)
                            : const Color(0xFFFEF2F2),
                        borderColor: isDark
                            ? const Color(0xFF991B1B)
                            : const Color(0xFFFECACA),
                      ),
                    ),
                  ],
                ),
              ),

              // Multi-Select Header Bar when active
              if (_multiSelectMode)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF102A1E)
                          : const Color(0xFFEAFBF0),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Brand.green.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.done_all_rounded,
                          size: 18,
                          color: Brand.green,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_selectedAnimalIds.length} of ${animals.length} animals selected',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF86EFAC)
                                  : Brand.forest,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const Key('daily_care_select_all_btn'),
                          onPressed: () {
                            setState(() {
                              if (_selectedAnimalIds.length == animals.length) {
                                _selectedAnimalIds.clear();
                              } else {
                                _selectedAnimalIds
                                  ..clear()
                                  ..addAll(animals.map((a) => a.id));
                              }
                            });
                          },
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            _selectedAnimalIds.length == animals.length
                                ? 'Clear'
                                : 'Select All',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Per-Animal Daily Care Cards
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: animals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final animal = animals[idx];
                    final summary = _careRepo.getDaySummary(
                      animal,
                      _selectedDate,
                    );
                    final planProgress = _careRepo.getTreatmentProgress(
                      animal.id,
                    );
                    final isSelected = _selectedAnimalIds.contains(animal.id);

                    final Color statusColor;
                    final Color statusBg;
                    final String statusText;
                    if (summary.hasMissed) {
                      statusColor = isDark
                          ? const Color(0xFFF87171)
                          : const Color(0xFFDC2626);
                      statusBg = isDark
                          ? const Color(0xFF331619)
                          : const Color(0xFFFEF2F2);
                      statusText = '${summary.missedTasks} Missed';
                    } else if (summary.isFullyCompleted) {
                      statusColor = isDark
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFF15803D);
                      statusBg = isDark
                          ? const Color(0xFF102A1E)
                          : const Color(0xFFEAFBF0);
                      statusText =
                          'Done ${summary.completedTasks}/${summary.totalTasks}';
                    } else {
                      statusColor = isDark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFD97706);
                      statusBg = isDark
                          ? const Color(0xFF2D210E)
                          : const Color(0xFFFFF8E6);
                      statusText =
                          '${summary.completedTasks}/${summary.totalTasks} Done';
                    }

                    return Material(
                      color: isSelected
                          ? (isDark
                                ? const Color(0xFF102A1E)
                                : const Color(0xFFF0FDF4))
                          : (summary.hasMissed
                                ? (isDark
                                      ? const Color(0xFF261215)
                                      : const Color(0xFFFFFBFB))
                                : cardBg),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF15803D)
                              : (summary.hasMissed
                                    ? const Color(0xFFDC2626)
                                          .withValues(alpha: 0.45)
                                    : border),
                          width: isSelected ? 1.6 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onLongPress: () {
                          setState(() {
                            _multiSelectMode = true;
                            _selectedAnimalIds.add(animal.id);
                          });
                        },
                        onTap: () {
                          if (_multiSelectMode) {
                            _toggleAnimalSelection(animal.id);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GoshalaAnimalDailyCareScreen(
                                  animal: animal,
                                  initialDate: _selectedDate,
                                ),
                              ),
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              if (_multiSelectMode) ...[
                                Checkbox(
                                  value: isSelected,
                                  activeColor: const Color(0xFF15803D),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  onChanged: (_) =>
                                      _toggleAnimalSelection(animal.id),
                                ),
                                const SizedBox(width: 4),
                              ] else ...[
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    summary.hasMissed
                                        ? Icons.warning_amber_rounded
                                        : (summary.isFullyCompleted
                                              ? Icons.check_circle_rounded
                                              : Icons.pets_rounded),
                                    color: statusColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            animal.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                              color: titleColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusBg,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            statusText,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${animal.species} • ${animal.age} • ${animal.status}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Treatment Plan: ${planProgress.statusLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: planProgress.isCompleted
                                            ? (isDark
                                                  ? const Color(0xFF4ADE80)
                                                  : const Color(0xFF15803D))
                                            : muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!_multiSelectMode)
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: muted.withValues(alpha: 0.7),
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
        bottomNavigationBar: _multiSelectMode && selectedAnimals.isNotEmpty
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      key: const Key('daily_care_bulk_update_btn'),
                      onPressed: () =>
                          _openBulkUpdateSheet(selectedAnimals, isDark),
                      icon: const Icon(Icons.done_all_rounded, size: 20),
                      label: Text(
                        'Update ${selectedAnimals.length} Animals in 1 Click',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// Per-Animal Daily Care Log Screen matching Image 2:
/// - Centered "Daily Care Log" header + "+ Add" button for custom tasks
/// - Date stepper pill: "< Today, 12 Jan 2024 >"
/// - Checklist rows (Morning Feed, Water Provided, Shelter Cleaning,
///   Health Observation, Treatment Plan Dose + custom tasks) with:
///   * Green check circle for Completed
///   * Outlined circle for Pending
///   * Red highlight & red badge for Missed
///   * Edit & Delete controls per task for this animal
/// - Linked Doctor Treatment Plan progress & completion
/// - Date-wise Overall Animal Analysis (Daily | Weekly | Monthly)
/// - Full-width green "Save Log" bottom button
class GoshalaAnimalDailyCareScreen extends StatefulWidget {
  const GoshalaAnimalDailyCareScreen({
    required this.animal,
    this.initialDate,
    super.key,
  });

  final Animal animal;
  final DateTime? initialDate;

  @override
  State<GoshalaAnimalDailyCareScreen> createState() =>
      _GoshalaAnimalDailyCareScreenState();
}

class _GoshalaAnimalDailyCareScreenState
    extends State<GoshalaAnimalDailyCareScreen> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GoshalaDailyCareRepository _careRepo =
      GoshalaDailyCareRepository.instance;

  late DateTime _selectedDate;
  late List<DailyCareTaskItem> _draftTasks;
  bool _isRemoteLoading = true;
  String? _remoteLoadError;
  int _remoteLoadGeneration = 0;
  int _analysisTabIndex = 0; // 0 = Daily, 1 = Weekly, 2 = Monthly

  @override
  void initState() {
    super.initState();
    _selectedDate = GoshalaDailyCareRepository.dateOnly(
      widget.initialDate ?? DateTime.now(),
    );
    _loadDraftForSelectedDate();
    _careRepo.addListener(_onRepoChanged);
    unawaited(_loadRemoteForSelectedDate());
  }

  @override
  void dispose() {
    _careRepo.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) {
      setState(() {
        _loadDraftForSelectedDate();
      });
    }
  }

  void _loadDraftForSelectedDate() {
    _draftTasks = List<DailyCareTaskItem>.from(
      _careRepo.getTasksForDate(widget.animal, _selectedDate),
    );
  }

  Future<void> _loadRemoteForSelectedDate() async {
    final generation = ++_remoteLoadGeneration;
    if (mounted) {
      setState(() {
        if (generation == _remoteLoadGeneration) {
          _isRemoteLoading = true;
          _remoteLoadError = null;
        }
      });
    }
    try {
      await _careRepo.loadFromBackend(widget.animal, _selectedDate);
    } on BackendApiException catch (error) {
      if (!mounted || generation != _remoteLoadGeneration) return;
      setState(() => _remoteLoadError = error.message);
    } finally {
      if (mounted && generation == _remoteLoadGeneration) {
        setState(() => _isRemoteLoading = false);
      }
    }
  }

  void _selectDate(DateTime date) {
    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    final clamped = date.isAfter(today)
        ? today
        : GoshalaDailyCareRepository.dateOnly(date);
    setState(() {
      _selectedDate = clamped;
      _loadDraftForSelectedDate();
    });
    unawaited(_loadRemoteForSelectedDate());
  }

  Future<void> _pickDate() async {
    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 1),
      lastDate: today,
    );
    if (picked != null && mounted) {
      _selectDate(picked);
    }
  }

  void _toggleTask(int index) {
    if (_isRemoteLoading || _remoteLoadError != null) return;
    setState(() {
      final current = _draftTasks[index];
      final nextStatus = current.status == DailyCareTaskStatus.completed
          ? (GoshalaDailyCareRepository.isPastDate(_selectedDate)
                ? DailyCareTaskStatus.missed
                : DailyCareTaskStatus.pending)
          : DailyCareTaskStatus.completed;
      _draftTasks[index] = current.copyWith(status: nextStatus);
    });
  }

  void _setTaskStatus(int index, DailyCareTaskStatus status) {
    setState(() {
      _draftTasks[index] = _draftTasks[index].copyWith(status: status);
    });
  }

  Future<void> _openAddOrEditTaskSheet({
    DailyCareTaskItem? existing,
    required bool isDark,
  }) async {
    if (_isRemoteLoading || _remoteLoadError != null) return;
    final result = await showModalBottomSheet<DailyCareTaskItem>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? Brand.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CareTaskEditorSheet(
        animalName: widget.animal.name,
        existing: existing,
        isDark: isDark,
      ),
    );

    if (result != null && mounted) {
      if (existing == null) {
        await _careRepo.addCustomTask(
          widget.animal,
          _selectedDate,
          title: result.title,
          subtitle: result.subtitle,
          initialStatus: result.status,
          isTreatmentTask: result.isTreatmentTask,
        );
      } else {
        await _careRepo.editTask(widget.animal, _selectedDate, result);
      }
    }
  }

  Future<void> _deleteTask(DailyCareTaskItem task) async {
    if (_isRemoteLoading || _remoteLoadError != null) return;
    await _careRepo.deleteTask(widget.animal, _selectedDate, task.id);
    if (!mounted) return;
    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          'Removed "${task.title}" for ${widget.animal.name}.',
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

  Future<void> _saveLog() async {
    if (_isRemoteLoading || _remoteLoadError != null) return;
    try {
      await _careRepo.saveTasksForDate(
        widget.animal,
        _selectedDate,
        _draftTasks,
      );
    } on BackendApiException catch (error) {
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.red.shade700,
        ),
      );
      if (error.statusCode == 409) {
        unawaited(_loadRemoteForSelectedDate());
      }
      return;
    }
    if (!mounted) return;
    final completed = _draftTasks
        .where((t) => t.status == DailyCareTaskStatus.completed)
        .length;
    final missed = _draftTasks
        .where((t) => t.status == DailyCareTaskStatus.missed)
        .length;

    _messengerKey.currentState?.hideCurrentSnackBar();
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          missed > 0
              ? 'Saved: $completed/${_draftTasks.length} completed, $missed missed.'
              : 'Daily care log saved ($completed/${_draftTasks.length} completed).',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: missed > 0 ? Colors.red.shade700 : Brand.forest,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

    final today = GoshalaDailyCareRepository.dateOnly(DateTime.now());
    final canGoNext = _selectedDate.isBefore(today);
    final canEdit = !_isRemoteLoading && _remoteLoadError == null;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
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
          title: Column(
            children: [
              Text(
                'Daily Care Log',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              Text(
                '${widget.animal.name} • ${widget.animal.species}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              key: const Key('daily_care_add_task_btn'),
              tooltip: 'Add Care Task',
              onPressed: canEdit
                  ? () => _openAddOrEditTaskSheet(isDark: isDark)
                  : null,
              icon: Icon(
                Icons.add_circle_outline_rounded,
                color: isDark ? const Color(0xFF86EFAC) : Brand.green,
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              if (_isRemoteLoading) const LinearProgressIndicator(minHeight: 2),
              if (_remoteLoadError != null)
                MaterialBanner(
                  content: Text(_remoteLoadError!),
                  actions: [
                    TextButton(
                      onPressed: () => unawaited(_loadRemoteForSelectedDate()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                  children: [
                    // 1. Date Navigation Pill (Exact Match to Image 2)
                    _DateStepperPill(
                      label: _formatCareDateLabel(_selectedDate),
                      canGoNext: canGoNext,
                      isDark: isDark,
                      border: border,
                      titleColor: titleColor,
                      onPrev: () => _selectDate(
                        _selectedDate.subtract(const Duration(days: 1)),
                      ),
                      onNext: () => _selectDate(
                        _selectedDate.add(const Duration(days: 1)),
                      ),
                      onTapDate: _pickDate,
                    ),
                    const SizedBox(height: 14),

                    // 2. Daily Care Checklist Card (Exact Match to Image 2 + Missed color + Edit/Delete)
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.2 : 0.04,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _draftTasks.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: Text(
                                  'No care logs configured for ${widget.animal.name}. Tap + above to add one.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, color: muted),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < _draftTasks.length;
                                  i++
                                ) ...[
                                  _buildCareTaskRow(
                                    task: _draftTasks[i],
                                    index: i,
                                    isDark: isDark,
                                    titleColor: titleColor,
                                    muted: muted,
                                  ),
                                  if (i < _draftTasks.length - 1)
                                    Divider(
                                      height: 1,
                                      indent: 16,
                                      endIndent: 16,
                                      color: border.withValues(alpha: 0.75),
                                    ),
                                ],
                              ],
                            ),
                    ),

                    // 4. Overall Animal Care Analysis (Daily | Weekly | Monthly)
                    _buildAnalysisCard(
                      isDark: isDark,
                      cardBg: cardBg,
                      border: border,
                      titleColor: titleColor,
                      muted: muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                key: const Key('daily_care_save_log_btn'),
                onPressed: canEdit ? _saveLog : null,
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
                  'Save Log',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareTaskRow({
    required DailyCareTaskItem task,
    required int index,
    required bool isDark,
    required Color titleColor,
    required Color muted,
  }) {
    final isCompleted = task.status == DailyCareTaskStatus.completed;
    final isMissed = task.status == DailyCareTaskStatus.missed;

    final rowBg = isMissed
        ? (isDark ? const Color(0xFF331619) : const Color(0xFFFEF2F2))
        : Colors.transparent;

    final circleColor = isCompleted
        ? const Color(0xFF15803D)
        : (isMissed ? const Color(0xFFDC2626) : Colors.transparent);

    final circleBorder = isCompleted
        ? const Color(0xFF15803D)
        : (isMissed
              ? const Color(0xFFDC2626)
              : (isDark ? const Color(0xFF64748B) : const Color(0xFFCBD5E1)));

    return Material(
      color: rowBg,
      child: InkWell(
        key: Key('daily_care_task_row_${task.id}'),
        onTap: () => _toggleTask(index),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
          child: Row(
            children: [
              // Status Checkbox Circle (Green Check / Outlined Pending / Red Missed)
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: circleBorder, width: 2),
                ),
                child: isCompleted
                    ? const Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: Colors.white,
                      )
                    : (isMissed
                          ? const Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: Colors.white,
                            )
                          : null),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: isMissed
                                  ? (isDark
                                        ? const Color(0xFFFCA5A5)
                                        : const Color(0xFFB91C1C))
                                  : titleColor,
                            ),
                          ),
                        ),
                        if (isMissed) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Missed',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? const Color(0xFFF87171)
                                    : const Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: isMissed
                            ? (isDark
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFF991B1B))
                            : muted,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                key: Key('daily_care_task_menu_${task.id}'),
                tooltip: 'Task Options',
                icon: Icon(Icons.more_vert_rounded, size: 20, color: muted),
                onSelected: (choice) {
                  switch (choice) {
                    case 'completed':
                      _setTaskStatus(index, DailyCareTaskStatus.completed);
                      break;
                    case 'missed':
                      _setTaskStatus(index, DailyCareTaskStatus.missed);
                      break;
                    case 'pending':
                      _setTaskStatus(index, DailyCareTaskStatus.pending);
                      break;
                    case 'edit':
                      _openAddOrEditTaskSheet(existing: task, isDark: isDark);
                      break;
                    case 'delete':
                      _deleteTask(task);
                      break;
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'completed',
                    child: Text('Mark Completed'),
                  ),
                  PopupMenuItem(value: 'missed', child: Text('Mark Missed')),
                  PopupMenuItem(value: 'pending', child: Text('Mark Pending')),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'edit', child: Text('Edit Log')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Log',
                      style: TextStyle(color: Color(0xFFDC2626)),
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

  Widget _buildAnalysisCard({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color titleColor,
    required Color muted,
  }) {
    final dailySummary = _careRepo.getDaySummary(widget.animal, _selectedDate);
    final weeklyList = _careRepo.getWeeklyAnalysis(
      widget.animal,
      _selectedDate,
    );
    final monthlyList = _careRepo.getMonthlyAnalysis(
      widget.animal,
      _selectedDate,
    );

    return Container(
      key: const Key('daily_care_analysis_card'),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Care Analysis',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 10),

          // Daily | Weekly | Monthly Switcher
          Container(
            key: const Key('daily_care_analysis_tabs'),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? Brand.darkSurface : const Color(0xFFF2F5F2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: ['Daily', 'Weekly', 'Monthly'].asMap().entries.map((
                entry,
              ) {
                final idx = entry.key;
                final label = entry.value;
                final selected = _analysisTabIndex == idx;
                return Expanded(
                  child: Material(
                    color: selected
                        ? (isDark ? const Color(0xFF15803D) : Brand.forest)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(17),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _analysisTabIndex = idx),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected ? Colors.white : titleColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          if (_analysisTabIndex == 0)
            _buildDailyAnalysisBody(
              summary: dailySummary,
              isDark: isDark,
              titleColor: titleColor,
              muted: muted,
            )
          else if (_analysisTabIndex == 1)
            _buildWeeklyAnalysisBody(
              days: weeklyList,
              isDark: isDark,
              titleColor: titleColor,
              muted: muted,
            )
          else
            _buildMonthlyAnalysisBody(
              days: monthlyList,
              isDark: isDark,
              titleColor: titleColor,
              muted: muted,
            ),
        ],
      ),
    );
  }

  Widget _buildDailyAnalysisBody({
    required DailyCareDaySummary summary,
    required bool isDark,
    required Color titleColor,
    required Color muted,
  }) {
    final pct = (summary.completionRate * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Daily Completion ($pct%)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
            Text(
              '${summary.completedTasks}/${summary.totalTasks} tasks',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: summary.completionRate,
            minHeight: 8,
            backgroundColor: isDark
                ? Brand.darkBorder
                : Brand.green.withValues(alpha: 0.14),
            color: summary.hasMissed
                ? const Color(0xFFDC2626)
                : const Color(0xFF15803D),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _CareSummaryChip(
                label: 'Done',
                count: summary.completedTasks,
                color: const Color(0xFF15803D),
                bgColor: isDark
                    ? const Color(0xFF102A1E)
                    : const Color(0xFFEAFBF0),
                borderColor: isDark
                    ? const Color(0xFF166534)
                    : const Color(0xFFBBF7D0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CareSummaryChip(
                label: 'Pending',
                count: summary.pendingTasks,
                color: const Color(0xFFD97706),
                bgColor: isDark
                    ? const Color(0xFF2D210E)
                    : const Color(0xFFFFF8E6),
                borderColor: isDark
                    ? const Color(0xFFB45309)
                    : const Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CareSummaryChip(
                label: 'Missed',
                count: summary.missedTasks,
                color: const Color(0xFFDC2626),
                bgColor: isDark
                    ? const Color(0xFF331619)
                    : const Color(0xFFFEF2F2),
                borderColor: isDark
                    ? const Color(0xFF991B1B)
                    : const Color(0xFFFECACA),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeeklyAnalysisBody({
    required List<DailyCareDaySummary> days,
    required bool isDark,
    required Color titleColor,
    required Color muted,
  }) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final totalDone = days.fold<int>(0, (s, d) => s + d.completedTasks);
    final totalTasks = days.fold<int>(0, (s, d) => s + d.totalTasks);
    final totalMissed = days.fold<int>(0, (s, d) => s + d.missedTasks);
    final pct = totalTasks == 0 ? 0 : ((totalDone / totalTasks) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '7-Day Adherence: $pct%',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
            Text(
              '$totalDone Done • $totalMissed Missed',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: totalMissed > 0 ? const Color(0xFFDC2626) : muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: days.map((d) {
            final isSelectedDay = GoshalaDailyCareRepository.isSameDay(
              d.date,
              _selectedDate,
            );
            final barColor = d.hasMissed
                ? const Color(0xFFDC2626)
                : (d.isFullyCompleted
                      ? const Color(0xFF15803D)
                      : const Color(0xFFD97706));
            final dayShort = weekdays[d.date.weekday - 1];
            return Expanded(
              child: GestureDetector(
                onTap: () => _selectDate(d.date),
                child: Column(
                  children: [
                    Container(
                      height: 46,
                      width: 24,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        color: barColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: isSelectedDay
                            ? Border.all(color: barColor, width: 1.8)
                            : null,
                      ),
                      child: FractionallySizedBox(
                        heightFactor: d.completionRate.clamp(0.18, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      dayShort,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: isSelectedDay
                            ? FontWeight.w900
                            : FontWeight.w600,
                        color: isSelectedDay ? titleColor : muted,
                      ),
                    ),
                    Text(
                      '${d.date.day}',
                      style: TextStyle(fontSize: 10, color: muted),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        _colorLegendRow(muted),
      ],
    );
  }

  Widget _buildMonthlyAnalysisBody({
    required List<DailyCareDaySummary> days,
    required bool isDark,
    required Color titleColor,
    required Color muted,
  }) {
    final fullDays = days.where((d) => d.isFullyCompleted).length;
    final missedDays = days.where((d) => d.hasMissed).length;
    final totalDone = days.fold<int>(0, (s, d) => s + d.completedTasks);
    final totalAll = days.fold<int>(0, (s, d) => s + d.totalTasks);
    final pct = totalAll == 0 ? 0 : ((totalDone / totalAll) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Monthly Adherence: $pct%',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
            Text(
              '$fullDays Full • $missedDays Missed days',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: missedDays > 0 ? const Color(0xFFDC2626) : muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: days.map((d) {
            final isSelected = GoshalaDailyCareRepository.isSameDay(
              d.date,
              _selectedDate,
            );
            final cellColor = d.hasMissed
                ? const Color(0xFFDC2626)
                : (d.isFullyCompleted
                      ? const Color(0xFF15803D)
                      : const Color(0xFFD97706));
            return GestureDetector(
              onTap: () => _selectDate(d.date),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cellColor.withValues(alpha: isSelected ? 0.95 : 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: cellColor,
                    width: isSelected ? 1.8 : 0.8,
                  ),
                ),
                child: Text(
                  '${d.date.day}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : cellColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        _colorLegendRow(muted),
      ],
    );
  }

  Widget _colorLegendRow(Color muted) {
    Widget dot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: muted)),
      ],
    );

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        dot(const Color(0xFF15803D), 'Completed'),
        dot(const Color(0xFFD97706), 'Pending'),
        dot(const Color(0xFFDC2626), 'Missed'),
      ],
    );
  }
}

class _DateStepperPill extends StatelessWidget {
  const _DateStepperPill({
    required this.label,
    required this.canGoNext,
    required this.isDark,
    required this.border,
    required this.titleColor,
    required this.onPrev,
    required this.onNext,
    required this.onTapDate,
  });

  final String label;
  final bool canGoNext;
  final bool isDark;
  final Color border;
  final Color titleColor;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onTapDate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        key: const Key('daily_care_date_pill'),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? Brand.darkCard : const Color(0xFFF2F5F2),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: const Key('daily_care_prev_date_btn'),
              tooltip: 'Previous Day',
              visualDensity: VisualDensity.compact,
              onPressed: onPrev,
              icon: Icon(
                Icons.chevron_left_rounded,
                color: titleColor,
                size: 22,
              ),
            ),
            InkWell(
              onTap: onTapDate,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
              ),
            ),
            IconButton(
              key: const Key('daily_care_next_date_btn'),
              tooltip: 'Next Day',
              visualDensity: VisualDensity.compact,
              onPressed: canGoNext ? onNext : null,
              icon: Icon(
                Icons.chevron_right_rounded,
                color: canGoNext
                    ? titleColor
                    : titleColor.withValues(alpha: 0.3),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CareSummaryChip extends StatelessWidget {
  const _CareSummaryChip({
    required this.label,
    required this.count,
    required this.color,
    required this.bgColor,
    required this.borderColor,
  });

  final String label;
  final int count;
  final Color color;
  final Color bgColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Self-contained modal sheet for single-click bulk daily care update across
/// multiple selected Goshala animals.
class _BulkDailyCareUpdateSheet extends StatefulWidget {
  const _BulkDailyCareUpdateSheet({
    required this.animals,
    required this.date,
    required this.isDark,
  });

  final List<Animal> animals;
  final DateTime date;
  final bool isDark;

  @override
  State<_BulkDailyCareUpdateSheet> createState() =>
      _BulkDailyCareUpdateSheetState();
}

class _BulkDailyCareUpdateSheetState extends State<_BulkDailyCareUpdateSheet> {
  static const List<(String id, String title)> _standardTasks = [
    ('morning_feed', 'Morning Feed'),
    ('water_provided', 'Water Provided'),
    ('shelter_cleaning', 'Shelter Cleaning'),
    ('health_observation', 'Health Observation'),
    ('treatment_dose', 'Treatment Plan Dose (for under-treatment animals)'),
  ];

  final Set<String> _checkedIds = {
    'morning_feed',
    'water_provided',
    'shelter_cleaning',
    'health_observation',
    'treatment_dose',
  };

  DailyCareTaskStatus _targetStatus = DailyCareTaskStatus.completed;

  Future<void> _applyBulk() async {
    if (_checkedIds.isEmpty) return;
    await GoshalaDailyCareRepository.instance.bulkUpdateAnimals(
      animals: widget.animals,
      date: widget.date,
      taskIdsToUpdate: _checkedIds,
      targetStatus: _targetStatus,
      completeTreatmentPlanStep: _checkedIds.contains('treatment_dose'),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    final muted = widget.isDark ? Brand.darkMuted : Brand.muted;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.done_all_rounded, color: Brand.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bulk Daily Care Update',
                        style: TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w900,
                          color: titleColor,
                        ),
                      ),
                      Text(
                        '${widget.animals.length} animals • ${_formatCareDateLabel(widget.date)}',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: titleColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Set Status',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Completed'),
                  selected: _targetStatus == DailyCareTaskStatus.completed,
                  selectedColor: const Color(0xFF15803D),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _targetStatus == DailyCareTaskStatus.completed
                        ? Colors.white
                        : titleColor,
                  ),
                  onSelected: (_) => setState(
                    () => _targetStatus = DailyCareTaskStatus.completed,
                  ),
                ),
                ChoiceChip(
                  label: const Text('Missed'),
                  selected: _targetStatus == DailyCareTaskStatus.missed,
                  selectedColor: const Color(0xFFDC2626),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _targetStatus == DailyCareTaskStatus.missed
                        ? Colors.white
                        : titleColor,
                  ),
                  onSelected: (_) => setState(
                    () => _targetStatus = DailyCareTaskStatus.missed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._standardTasks.map((entry) {
              final checked = _checkedIds.contains(entry.$1);
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: const Color(0xFF15803D),
                value: checked,
                title: Text(
                  entry.$2,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                onChanged: (v) {
                  setState(() {
                    if (v == true) {
                      _checkedIds.add(entry.$1);
                    } else {
                      _checkedIds.remove(entry.$1);
                    }
                  });
                },
              );
            }),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                key: const Key('bulk_care_apply_btn'),
                onPressed: _checkedIds.isEmpty ? null : _applyBulk,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                label: Text(
                  'Apply to ${widget.animals.length} Animals',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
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
  }
}

/// Self-contained Add / Edit Care Task Sheet (safe TextEditingController disposal).
class _CareTaskEditorSheet extends StatefulWidget {
  const _CareTaskEditorSheet({
    required this.animalName,
    required this.isDark,
    this.existing,
  });

  final String animalName;
  final bool isDark;
  final DailyCareTaskItem? existing;

  @override
  State<_CareTaskEditorSheet> createState() => _CareTaskEditorSheetState();
}

class _CareTaskEditorSheetState extends State<_CareTaskEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late DailyCareTaskStatus _status;
  late bool _isTreatmentTask;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _subtitleCtrl = TextEditingController(
      text: widget.existing?.subtitle ?? '',
    );
    _status = widget.existing?.status ?? DailyCareTaskStatus.pending;
    _isTreatmentTask = widget.existing?.isTreatmentTask ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter a care task title.');
      return;
    }
    FocusScope.of(context).unfocus();
    final result = widget.existing != null
        ? widget.existing!.copyWith(
            title: title,
            subtitle: _subtitleCtrl.text.trim().isNotEmpty
                ? _subtitleCtrl.text.trim()
                : widget.existing!.subtitle,
            status: _status,
            isTreatmentTask: _isTreatmentTask,
          )
        : DailyCareTaskItem(
            id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
            title: title,
            subtitle: _subtitleCtrl.text.trim().isNotEmpty
                ? _subtitleCtrl.text.trim()
                : 'Daily shelter care',
            status: _status,
            isCustom: true,
            isTreatmentTask: _isTreatmentTask,
          );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDark ? Colors.white : Brand.forest;
    final isEdit = widget.existing != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.edit_note_rounded, color: Brand.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEdit
                          ? 'Edit Care Log (${widget.animalName})'
                          : 'Add Care Log (${widget.animalName})',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_rounded, color: titleColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('care_task_title_field'),
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Care Task Title *',
                  hintText: 'e.g. Evening Calcium Tonic, Hoof Wash',
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('care_task_subtitle_field'),
                controller: _subtitleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Details / Note',
                  hintText: 'e.g. 50 ml calcium syrup after evening feed',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<DailyCareTaskStatus>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(
                    value: DailyCareTaskStatus.completed,
                    child: Text('Completed'),
                  ),
                  DropdownMenuItem(
                    value: DailyCareTaskStatus.pending,
                    child: Text('Pending'),
                  ),
                  DropdownMenuItem(
                    value: DailyCareTaskStatus.missed,
                    child: Text('Missed'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _status = v ?? DailyCareTaskStatus.pending),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: const Color(0xFF15803D),
                value: _isTreatmentTask,
                title: const Text(
                  'Link to Treatment Plan completion',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                onChanged: (v) => setState(() => _isTreatmentTask = v ?? false),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('care_task_save_btn'),
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    isEdit ? 'Update Care Log' : 'Add Care Log',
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
}
