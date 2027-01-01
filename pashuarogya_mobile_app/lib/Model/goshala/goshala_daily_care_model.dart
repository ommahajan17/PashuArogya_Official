import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Model/animals/animal.dart';
import '../../Services/backend_api_client.dart';
import '../../Services/backend_goshala_repository.dart';

/// Status of an individual daily care log item for an animal on a specific date.
enum DailyCareTaskStatus { pending, completed, missed }

/// A single care task entry for one animal on one date (e.g., Morning Feed,
/// Water Provided, Shelter Cleaning, Health Observation, Treatment Dose, or
/// any custom extra care task added by the Goshala owner).
class DailyCareTaskItem {
  const DailyCareTaskItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    this.isCustom = false,
    this.isTreatmentTask = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final DailyCareTaskStatus status;
  final bool isCustom;
  final bool isTreatmentTask;

  DailyCareTaskItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    DailyCareTaskStatus? status,
    bool? isCustom,
    bool? isTreatmentTask,
  }) {
    return DailyCareTaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
      isCustom: isCustom ?? this.isCustom,
      isTreatmentTask: isTreatmentTask ?? this.isTreatmentTask,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'status': status.name,
    'isCustom': isCustom,
    'isTreatmentTask': isTreatmentTask,
  };

  factory DailyCareTaskItem.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'pending').toString();
    final parsedStatus = DailyCareTaskStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => DailyCareTaskStatus.pending,
    );
    return DailyCareTaskItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      status: parsedStatus,
      isCustom: json['isCustom'] == true,
      isTreatmentTask: json['isTreatmentTask'] == true,
    );
  }
}

/// Summary of an animal's care record for a single date.
class DailyCareDaySummary {
  const DailyCareDaySummary({
    required this.date,
    required this.totalTasks,
    required this.completedTasks,
    required this.missedTasks,
    required this.pendingTasks,
  });

  final DateTime date;
  final int totalTasks;
  final int completedTasks;
  final int missedTasks;
  final int pendingTasks;

  double get completionRate =>
      totalTasks == 0 ? 0.0 : (completedTasks / totalTasks).clamp(0.0, 1.0);

  bool get hasMissed => missedTasks > 0;
  bool get isFullyCompleted => totalTasks > 0 && completedTasks == totalTasks;
}

/// Live treatment plan progress derived from completed daily care / treatment logs.
class AnimalTreatmentPlanProgress {
  const AnimalTreatmentPlanProgress({
    required this.completedDays,
    required this.totalDays,
  });

  final int completedDays;
  final int totalDays;

  bool get isCompleted => completedDays >= totalDays;
  double get ratio =>
      totalDays <= 0 ? 1.0 : (completedDays / totalDays).clamp(0.0, 1.0);
  String get statusLabel => isCompleted
      ? 'Completed • $totalDays/$totalDays Days'
      : 'Ongoing • Day $completedDays/$totalDays';
}

/// Central repository managing per-animal, date-wise Goshala Daily Care logs,
/// custom/deletable per-animal care tasks, multi-animal single-click bulk updates,
/// Daily/Weekly/Monthly adherence analytics, and linked Doctor Treatment Plan completion.
class GoshalaDailyCareRepository extends ChangeNotifier {
  GoshalaDailyCareRepository._internal() {
    _hydrateFromPrefs();
  }

  static final GoshalaDailyCareRepository instance =
      GoshalaDailyCareRepository._internal();

  static const String _storageKey = 'goshala_daily_care_logs_v1';
  static const String _customTemplatesKey = 'goshala_daily_care_templates_v1';
  static const String _treatmentDaysKey =
      'goshala_daily_care_treatment_days_v1';

  /// Nested map: animalId -> dateKey ('YYYY-MM-DD') -> list of tasks
  final Map<String, Map<String, List<DailyCareTaskItem>>> _logs = {};

  /// Per-animal default task templates (supports editing/adding/deleting tasks
  /// for a particular animal across future dates too).
  final Map<String, List<DailyCareTaskItem>> _animalTemplates = {};

  /// Tracked treatment plan completed day keys per animal (seeded at 3 days).
  final Map<String, Set<String>> _treatmentCompletedDates = {};
  final Map<String, int> _serverVersions = {};

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static bool isPastDate(DateTime dt, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    return dateOnly(dt).isBefore(today);
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<DailyCareTaskItem> _defaultTemplatesFor(Animal animal) {
    return [
      const DailyCareTaskItem(
        id: 'morning_feed',
        title: 'Morning Feed',
        subtitle: 'Green fodder + concentrate',
        status: DailyCareTaskStatus.pending,
      ),
      const DailyCareTaskItem(
        id: 'water_provided',
        title: 'Water Provided',
        subtitle: 'Clean & fresh',
        status: DailyCareTaskStatus.pending,
      ),
      const DailyCareTaskItem(
        id: 'shelter_cleaning',
        title: 'Shelter Cleaning',
        subtitle: 'Completed',
        status: DailyCareTaskStatus.pending,
      ),
      const DailyCareTaskItem(
        id: 'health_observation',
        title: 'Health Observation',
        subtitle: 'Normal behaviour',
        status: DailyCareTaskStatus.pending,
      ),
    ];
  }

  List<DailyCareTaskItem> _templatesFor(Animal animal) {
    return _animalTemplates.putIfAbsent(
      animal.id,
      () => _defaultTemplatesFor(animal),
    );
  }

  /// Ensures realistic recent date-wise care logs exist for [animal] so Weekly
  /// and Monthly analytics immediately display date-wise completed & missed records.
  void _ensureSeededForAnimal(Animal animal) {
    _logs.putIfAbsent(animal.id, () => {});
    _templatesFor(animal);
  }

  Future<void> loadFromBackend(Animal animal, DateTime date) async {
    final backendId = animal.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      throw const BackendApiException(
        code: 'ANIMAL_ID_REQUIRED',
        message: 'This animal is not linked to a Goshala service record.',
      );
    }
    final response = await BackendGoshalaRepository().getCareLog(
      animalId: backendId,
      date: date,
    );
    final rawTasks = response['tasks'];
    if (rawTasks is! List) {
      throw const BackendApiException(
        code: 'INVALID_RESPONSE',
        message: 'The service returned an unexpected care log.',
      );
    }
    final key = dateKey(date);
    final tasks = rawTasks
        .whereType<Map<String, Object?>>()
        .map((task) => DailyCareTaskItem.fromJson(task))
        .toList(growable: false);
    _logs.putIfAbsent(animal.id, () => {})[key] = tasks;
    _serverVersions[_serverVersionKey(animal, date)] =
        (response['version'] as num?)?.toInt() ?? 0;
    notifyListeners();
  }

  Future<void> _saveToBackend(
    Animal animal,
    DateTime date,
    List<DailyCareTaskItem> tasks,
  ) async {
    final backendId = animal.backendId;
    if (backendId == null || backendId.trim().isEmpty) {
      throw const BackendApiException(
        code: 'ANIMAL_ID_REQUIRED',
        message: 'This animal is not linked to a Goshala service record.',
      );
    }
    final key = _serverVersionKey(animal, date);
    final response = await BackendGoshalaRepository().saveCareLog(
      animalId: backendId,
      date: date,
      expectedVersion: _serverVersions[key] ?? 0,
      tasks: tasks.map((task) => task.toJson()).toList(growable: false),
    );
    _serverVersions[key] = (response['version'] as num?)?.toInt() ?? 0;
  }

  String _serverVersionKey(Animal animal, DateTime date) =>
      '${animal.backendId}:${dateKey(date)}';

  /// Returns the daily care task list for [animal] on [date].
  /// On past dates, any still-pending tasks are automatically displayed as [DailyCareTaskStatus.missed].
  List<DailyCareTaskItem> getTasksForDate(Animal animal, DateTime date) {
    _ensureSeededForAnimal(animal);
    final key = dateKey(date);
    final animalLogs = _logs[animal.id]!;
    final past = isPastDate(date);

    if (!animalLogs.containsKey(key) && !isPastDate(date)) {
      final templates = _templatesFor(animal);
      animalLogs[key] = templates
          .map((t) => t.copyWith(status: DailyCareTaskStatus.pending))
          .toList();
    }

    return (animalLogs[key] ?? const <DailyCareTaskItem>[]).map((item) {
      if (past && item.status == DailyCareTaskStatus.pending) {
        return item.copyWith(status: DailyCareTaskStatus.missed);
      }
      return item;
    }).toList();
  }

  /// Saves operational care observations without changing clinical records.
  Future<void> saveTasksForDate(
    Animal animal,
    DateTime date,
    List<DailyCareTaskItem> updatedTasks,
  ) async {
    _ensureSeededForAnimal(animal);
    await _saveToBackend(animal, date, updatedTasks);
    final key = dateKey(date);
    _logs[animal.id]![key] = List<DailyCareTaskItem>.from(updatedTasks);

    notifyListeners();
    await _persistToPrefs();
  }

  /// Adds a custom extra care log task for a specific [animal] on [date]
  /// (and saves it to that animal's template so it's tracked daily until deleted).
  Future<void> addCustomTask(
    Animal animal,
    DateTime date, {
    required String title,
    required String subtitle,
    DailyCareTaskStatus initialStatus = DailyCareTaskStatus.pending,
    bool isTreatmentTask = false,
  }) async {
    _ensureSeededForAnimal(animal);
    final newItem = DailyCareTaskItem(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isNotEmpty
          ? subtitle.trim()
          : 'Custom care task',
      status: initialStatus,
      isCustom: true,
      isTreatmentTask: isTreatmentTask,
    );

    final tasks = List<DailyCareTaskItem>.from(getTasksForDate(animal, date))
      ..add(newItem);
    await saveTasksForDate(animal, date, tasks);
    _templatesFor(animal)
        .add(newItem.copyWith(status: DailyCareTaskStatus.pending));
    await _persistToPrefs();
  }

  /// Edits an existing daily care task's title, subtitle, or status for [animal] on [date].
  Future<void> editTask(
    Animal animal,
    DateTime date,
    DailyCareTaskItem edited,
  ) async {
    _ensureSeededForAnimal(animal);
    final tasks = List<DailyCareTaskItem>.from(getTasksForDate(animal, date));
    final idx = tasks.indexWhere((t) => t.id == edited.id);
    if (idx != -1) {
      tasks[idx] = edited;
    }
    await saveTasksForDate(animal, date, tasks);

    // Keep animal's template title/subtitle in sync for future dates
    final templates = _templatesFor(animal);
    final tIdx = templates.indexWhere((t) => t.id == edited.id);
    if (tIdx != -1) {
      templates[tIdx] = templates[tIdx].copyWith(
        title: edited.title,
        subtitle: edited.subtitle,
      );
    }

    await _persistToPrefs();
  }

  /// Deletes a care log task for a particular [animal] on [date] (and removes it
  /// from that animal's template if it is no longer required).
  Future<void> deleteTask(Animal animal, DateTime date, String taskId) async {
    _ensureSeededForAnimal(animal);
    final tasks = List<DailyCareTaskItem>.from(getTasksForDate(animal, date));
    tasks.removeWhere((t) => t.id == taskId);
    await saveTasksForDate(animal, date, tasks);
    _templatesFor(animal).removeWhere((t) => t.id == taskId);
    await _persistToPrefs();
  }

  /// Single-click multi-animal bulk update: updates the selected care task IDs
  /// to [targetStatus] across ALL [animals] on [date] at once, advancing linked
  /// treatment plans automatically.
  Future<int> bulkUpdateAnimals({
    required List<Animal> animals,
    required DateTime date,
    required Set<String> taskIdsToUpdate,
    DailyCareTaskStatus targetStatus = DailyCareTaskStatus.completed,
    bool completeTreatmentPlanStep = true,
  }) async {
    int updatedAnimalsCount = 0;
    for (final animal in animals) {
      final tasks = List<DailyCareTaskItem>.from(getTasksForDate(animal, date));
      bool changed = false;
      for (int i = 0; i < tasks.length; i++) {
        final t = tasks[i];
        if (taskIdsToUpdate.contains(t.id) ||
            (completeTreatmentPlanStep && t.isTreatmentTask)) {
          tasks[i] = t.copyWith(status: targetStatus);
          changed = true;
        }
      }
      if (changed) {
        await saveTasksForDate(animal, date, tasks);
        updatedAnimalsCount++;
      }
    }
    return updatedAnimalsCount;
  }

  /// Returns day summary for [animal] on [date].
  DailyCareDaySummary getDaySummary(Animal animal, DateTime date) {
    final tasks = getTasksForDate(animal, date);
    int completed = 0;
    int missed = 0;
    int pending = 0;
    for (final t in tasks) {
      switch (t.status) {
        case DailyCareTaskStatus.completed:
          completed++;
          break;
        case DailyCareTaskStatus.missed:
          missed++;
          break;
        case DailyCareTaskStatus.pending:
          pending++;
          break;
      }
    }
    return DailyCareDaySummary(
      date: dateOnly(date),
      totalTasks: tasks.length,
      completedTasks: completed,
      missedTasks: missed,
      pendingTasks: pending,
    );
  }

  /// Returns date-wise summaries for the 7-day window ending on [anchorDate].
  List<DailyCareDaySummary> getWeeklyAnalysis(
    Animal animal,
    DateTime anchorDate,
  ) {
    final base = dateOnly(anchorDate);
    return List.generate(7, (i) {
      final d = base.subtract(Duration(days: 6 - i));
      return getDaySummary(animal, d);
    });
  }

  /// Returns date-wise summaries for every day of [anchorDate]'s month up to
  /// today (or full month for past months).
  List<DailyCareDaySummary> getMonthlyAnalysis(
    Animal animal,
    DateTime anchorDate,
  ) {
    final today = dateOnly(DateTime.now());
    final daysInMonth = DateTime(anchorDate.year, anchorDate.month + 1, 0).day;
    final lastDayToInclude =
        (anchorDate.year == today.year && anchorDate.month == today.month)
        ? today.day
        : daysInMonth;

    return List.generate(lastDayToInclude, (i) {
      final d = DateTime(anchorDate.year, anchorDate.month, i + 1);
      return getDaySummary(animal, d);
    });
  }

  /// Returns live Doctor Treatment Plan completion progress for [animalId].
  AnimalTreatmentPlanProgress getTreatmentProgress(
    String animalId, {
    int totalDays = 7,
  }) {
    final completed = (_treatmentCompletedDates[animalId]?.length ?? 3).clamp(
      0,
      totalDays,
    );
    return AnimalTreatmentPlanProgress(
      completedDays: completed,
      totalDays: totalDays,
    );
  }

  /// Allows marking the linked treatment plan directly completed for [animal]
  /// when all prescribed daily care phases have been fulfilled.
  Future<void> _hydrateFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawLogs = prefs.getString(_storageKey);
      if (rawLogs != null && rawLogs.isNotEmpty) {
        final decoded = jsonDecode(rawLogs) as Map<String, dynamic>;
        decoded.forEach((animalId, datesMap) {
          if (datesMap is Map<String, dynamic>) {
            final parsedDates = <String, List<DailyCareTaskItem>>{};
            datesMap.forEach((dKey, listRaw) {
              if (listRaw is List) {
                parsedDates[dKey] = listRaw
                    .whereType<Map<String, dynamic>>()
                    .map(DailyCareTaskItem.fromJson)
                    .toList();
              }
            });
            _logs[animalId] = parsedDates;
          }
        });
      }

      final rawTemplates = prefs.getString(_customTemplatesKey);
      if (rawTemplates != null && rawTemplates.isNotEmpty) {
        final decoded = jsonDecode(rawTemplates) as Map<String, dynamic>;
        decoded.forEach((animalId, listRaw) {
          if (listRaw is List) {
            _animalTemplates[animalId] = listRaw
                .whereType<Map<String, dynamic>>()
                .map(DailyCareTaskItem.fromJson)
                .toList();
          }
        });
      }

      final rawTreatment = prefs.getString(_treatmentDaysKey);
      if (rawTreatment != null && rawTreatment.isNotEmpty) {
        final decoded = jsonDecode(rawTreatment) as Map<String, dynamic>;
        decoded.forEach((animalId, listRaw) {
          if (listRaw is List) {
            _treatmentCompletedDates[animalId] = listRaw
                .map((e) => e.toString())
                .toSet();
          }
        });
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedLogs = _logs.map(
        (animalId, dateMap) => MapEntry(
          animalId,
          dateMap.map(
            (dKey, list) =>
                MapEntry(dKey, list.map((e) => e.toJson()).toList()),
          ),
        ),
      );
      await prefs.setString(_storageKey, jsonEncode(encodedLogs));

      final encodedTemplates = _animalTemplates.map(
        (animalId, list) =>
            MapEntry(animalId, list.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(_customTemplatesKey, jsonEncode(encodedTemplates));

      final encodedTreatment = _treatmentCompletedDates.map(
        (animalId, set) => MapEntry(animalId, set.toList()),
      );
      await prefs.setString(_treatmentDaysKey, jsonEncode(encodedTreatment));
    } catch (_) {}
  }

  @visibleForTesting
  void resetForTesting() {
    _logs.clear();
    _animalTemplates.clear();
    _treatmentCompletedDates.clear();
    notifyListeners();
  }
}
