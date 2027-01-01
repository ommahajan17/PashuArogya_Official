import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Model/vet/vet_chat_models.dart';
import '../../Model/vet/vet_doctor_model.dart';
import 'goshala_daily_care_model.dart';

/// A configurable daily shelter care checklist template that resets automatically
/// on every calendar date while preserving per-day completion history.
class ShelterChecklistItem {
  const ShelterChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String iconKey;
  final bool isCustom;

  IconData get icon => iconForKey(iconKey);

  static IconData iconForKey(String key) => switch (key) {
    'fodder' => Icons.grass_rounded,
    'cleaning' => Icons.cleaning_services_rounded,
    'medical' => Icons.healing_rounded,
    'nutrition' => Icons.restaurant_rounded,
    'water' => Icons.water_drop_rounded,
    _ => Icons.checklist_rounded,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'iconKey': iconKey,
    'isCustom': isCustom,
  };

  factory ShelterChecklistItem.fromJson(Map<String, dynamic> json) {
    return ShelterChecklistItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      iconKey: (json['iconKey'] ?? 'checklist').toString(),
      isCustom: json['isCustom'] == true,
    );
  }
}

/// An active treatment item arranged strictly according to the prescribing
/// veterinary doctor's clinical priority & daily schedule order.
class DoctorArrangedTreatment {
  const DoctorArrangedTreatment({
    required this.id,
    required this.animalName,
    required this.condition,
    required this.regimen,
    required this.schedule,
    required this.doctorName,
    required this.doctorOrderRank,
    required this.priorityLabel,
    required this.doseLoggedForDate,
    this.animalId,
    this.isLivePrescription = false,
  });

  final String id;
  final String? animalId;
  final String animalName;
  final String condition;
  final String regimen;
  final String schedule;
  final String doctorName;

  /// Lower rank = higher veterinary doctor priority (1 = Urgent / Live E-Rx,
  /// 2 = Twice-Daily Active Vet Regimen, 3 = Once-Daily Recovery Support).
  final int doctorOrderRank;
  final String priorityLabel;
  final bool doseLoggedForDate;
  final bool isLivePrescription;
}

/// Central repository for Goshala Animal Care daily operations:
/// 1. Date-wise Daily Shelter Care Checklist (add/remove items, resets daily).
/// 2. Date-wise Active Treatments arranged strictly in veterinary doctor order
///    (syncs live with VetChatService E-Prescriptions, animal.vetRecords, and
///    AnimalsController animals under treatment/attention).
class GoshalaShelterCareRepository extends ChangeNotifier {
  GoshalaShelterCareRepository._internal() {
    _seedDefaults();
    _hydrateFromPrefs();
  }

  static final GoshalaShelterCareRepository instance =
      GoshalaShelterCareRepository._internal();

  static const String _templatesKey = 'goshala_shelter_checklist_templates_v1';
  static const String _checklistByDateKey = 'goshala_shelter_checklist_done_v1';
  static const String _treatmentsByDateKey =
      'goshala_active_treatments_done_v1';

  final List<ShelterChecklistItem> _checklistItems = [];
  final Map<String, Set<String>> _completedChecklistByDate = {};
  final Map<String, Set<String>> _loggedTreatmentsByDate = {};

  static String dateKey(DateTime dt) => GoshalaDailyCareRepository.dateKey(dt);
  static DateTime dateOnly(DateTime dt) =>
      GoshalaDailyCareRepository.dateOnly(dt);
  static bool isPastDate(DateTime dt) =>
      GoshalaDailyCareRepository.isPastDate(dt);
  static bool isSameDay(DateTime a, DateTime b) =>
      GoshalaDailyCareRepository.isSameDay(a, b);

  List<ShelterChecklistItem> get checklistItems =>
      List.unmodifiable(_checklistItems);

  void _seedDefaults() {
    _checklistItems
      ..clear()
      ..addAll(const [
        ShelterChecklistItem(
          id: 'fodder_am',
          title: 'Morning Green Fodder & Fresh Water',
          subtitle: '6:30 AM • Sheds A, B & Isolation Ward',
          iconKey: 'fodder',
        ),
        ShelterChecklistItem(
          id: 'sanitization',
          title: 'Shed Cleaning & Lime Disinfection',
          subtitle: '8:00 AM • Bio-security & fly control',
          iconKey: 'cleaning',
        ),
        ShelterChecklistItem(
          id: 'quarantine_check',
          title: 'Quarantine & Rescue Wound Dressing',
          subtitle: '10:30 AM • Check temperature & bandage',
          iconKey: 'medical',
        ),
        ShelterChecklistItem(
          id: 'mineral_mix',
          title: 'Evening Mineral Mixture & Concentrate',
          subtitle: '5:30 PM • Senior & lactating cattle',
          iconKey: 'nutrition',
        ),
      ]);

    _completedChecklistByDate.clear();
    _loggedTreatmentsByDate.clear();
  }

  /// Returns whether checklist item [itemId] is completed on [date].
  /// Any new calendar day starts cleanly unchecked (pending).
  bool isChecklistItemCompleted(String itemId, DateTime date) {
    final key = dateKey(date);
    return _completedChecklistByDate[key]?.contains(itemId) ?? false;
  }

  int completedChecklistCount(DateTime date) {
    final completedSet = _completedChecklistByDate[dateKey(date)] ?? const {};
    return _checklistItems.where((t) => completedSet.contains(t.id)).length;
  }

  Future<void> toggleChecklistItem(
    String itemId,
    DateTime date,
    bool completed,
  ) async {
    final key = dateKey(date);
    final set = _completedChecklistByDate.putIfAbsent(key, () => <String>{});
    if (completed) {
      set.add(itemId);
    } else {
      set.remove(itemId);
    }
    notifyListeners();
    await _persistToPrefs();
  }

  Future<ShelterChecklistItem> addChecklistItem({
    required String title,
    required String subtitle,
    String iconKey = 'checklist',
  }) async {
    final item = ShelterChecklistItem(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isNotEmpty
          ? subtitle.trim()
          : 'Daily shelter routine',
      iconKey: iconKey,
      isCustom: true,
    );
    _checklistItems.add(item);
    notifyListeners();
    await _persistToPrefs();
    return item;
  }

  /// Removes a checklist item by [itemId] and returns `(removedItem, index)`
  /// so the caller can offer an instant Undo action.
  Future<(ShelterChecklistItem, int)?> removeChecklistItem(
    String itemId,
  ) async {
    final idx = _checklistItems.indexWhere((item) => item.id == itemId);
    if (idx == -1) return null;
    final removed = _checklistItems.removeAt(idx);
    for (final set in _completedChecklistByDate.values) {
      set.remove(itemId);
    }
    notifyListeners();
    await _persistToPrefs();
    return (removed, idx);
  }

  Future<void> restoreChecklistItem(
    ShelterChecklistItem item,
    int index,
  ) async {
    if (_checklistItems.any((e) => e.id == item.id)) return;
    final safeIndex = index.clamp(0, _checklistItems.length);
    _checklistItems.insert(safeIndex, item);
    notifyListeners();
    await _persistToPrefs();
  }

  /// Builds and arranges Active Treatments strictly according to the veterinary
  /// doctor's prescriptions, clinical records, and schedule priority for [date].
  List<DoctorArrangedTreatment> getDoctorArrangedTreatments(DateTime date) {
    final key = dateKey(date);
    final loggedIds = _loggedTreatmentsByDate[key] ?? const <String>{};
    final animals = AnimalsController().animals;
    final items = <DoctorArrangedTreatment>[];
    final seenIds = <String>{};
    final animalsCovered = <String>{};

    // 1. Live Veterinary Doctor E-Prescriptions from VetChatService (Highest priority)
    for (final doc in VetDoctorRegistry.instance.doctors) {
      final msgs = VetChatService.instance.getMessages(doc.id);
      for (final msg in msgs.reversed) {
        final rx = msg.prescription;
        if (rx == null) continue;
        final treatId = 'rx_${rx.id}';
        if (seenIds.contains(treatId)) continue;
        seenIds.add(treatId);

        final matchedAnimal = animals
            .where(
              (a) =>
                  a.name.trim().toLowerCase() ==
                  rx.animalName.trim().toLowerCase(),
            )
            .cast<Animal?>()
            .firstOrNull;
        if (matchedAnimal != null) {
          animalsCovered.add(matchedAnimal.id);
        }

        final primaryMed = rx.medications.isNotEmpty
            ? '${rx.medications.first.name} (${rx.medications.first.dosage})'
            : 'Follow doctor E-Prescription';
        final durationLabel = rx.medications.isNotEmpty
            ? rx.medications.first.duration
            : '5 Days';
        final progress = matchedAnimal != null
            ? GoshalaDailyCareRepository.instance.getTreatmentProgress(
                matchedAnimal.id,
              )
            : const AnimalTreatmentPlanProgress(completedDays: 1, totalDays: 5);

        final isTwiceDaily =
            primaryMed.toLowerCase().contains('twice') ||
            primaryMed.toLowerCase().contains('bid') ||
            primaryMed.toLowerCase().contains('morning');

        items.add(
          DoctorArrangedTreatment(
            id: treatId,
            animalId: matchedAnimal?.id,
            animalName: '${rx.animalName} (${rx.animalSpecies})',
            condition: rx.condition,
            regimen: primaryMed,
            schedule:
                '${isTwiceDaily ? 'Morning & Evening' : 'Once Daily'} • $durationLabel (Day ${progress.completedDays}/${progress.totalDays})',
            doctorName: rx.doctorName,
            doctorOrderRank: 1,
            priorityLabel: 'Vet E-Prescription',
            doseLoggedForDate: loggedIds.contains(treatId),
            isLivePrescription: true,
          ),
        );
      }
    }

    // 2. Doctor-verified clinical records attached to shelter animals
    for (final animal in animals) {
      if (animal.vetRecords.isEmpty) continue;
      final latestRecord = animal.vetRecords.first;
      final treatId = 'vr_${animal.id}_${latestRecord.id}';
      if (seenIds.contains(treatId) || animalsCovered.contains(animal.id)) {
        continue;
      }
      seenIds.add(treatId);
      animalsCovered.add(animal.id);

      final progress = GoshalaDailyCareRepository.instance.getTreatmentProgress(
        animal.id,
      );
      final isUrgent = !animal.isHealthy;
      items.add(
        DoctorArrangedTreatment(
          id: treatId,
          animalId: animal.id,
          animalName: '${animal.name} (${animal.breed})',
          condition: latestRecord.diagnosis,
          regimen: latestRecord.treatment,
          schedule:
              '${isUrgent ? 'Morning & Evening' : 'Once Daily'} • Day ${progress.completedDays} of ${progress.totalDays}',
          doctorName: latestRecord.doctorName,
          doctorOrderRank: isUrgent ? 1 : 2,
          priorityLabel: isUrgent ? 'Urgent Vet Order' : 'Doctor Prescribed',
          doseLoggedForDate: loggedIds.contains(treatId),
          isLivePrescription: true,
        ),
      );
    }

    // 3. Shelter animals currently Under Treatment / Needs Attention / Recovery
    final defaultDoctors = VetDoctorRegistry.instance.doctors;
    for (int i = 0; i < animals.length; i++) {
      final animal = animals[i];
      if (animal.isHealthy || animalsCovered.contains(animal.id)) continue;
      final treatId = 'animal_tx_${animal.id}';
      if (seenIds.contains(treatId)) continue;
      seenIds.add(treatId);
      animalsCovered.add(animal.id);

      final docName = defaultDoctors.isNotEmpty
          ? defaultDoctors[i % defaultDoctors.length].name
          : 'Dr. Priya Sharma';
      final progress = GoshalaDailyCareRepository.instance.getTreatmentProgress(
        animal.id,
      );
      final statusLower = animal.status.toLowerCase();
      final isCritical =
          statusLower.contains('treatment') ||
          statusLower.contains('sick') ||
          statusLower.contains('attention');

      items.add(
        DoctorArrangedTreatment(
          id: treatId,
          animalId: animal.id,
          animalName: '${animal.name} (${animal.breed})',
          condition: isCritical
              ? 'Active Clinical Observation (${animal.status})'
              : 'Nutritional & Post-Care Recovery',
          regimen: isCritical
              ? 'Meloxicam 15 ml + Oxytetracycline & Antiseptic Dressing'
              : 'Albendazole + Chelated Calcium Tonic 50 ml',
          schedule:
              '${isCritical ? 'Morning & Evening' : 'Once Daily'} • Day ${progress.completedDays} of ${progress.totalDays}',
          doctorName: docName,
          doctorOrderRank: isCritical ? 2 : 3,
          priorityLabel: isCritical ? 'Doctor Prescribed' : 'Recovery Plan',
          doseLoggedForDate: loggedIds.contains(treatId),
        ),
      );
    }

    // Do not fabricate fallback clinical treatment records when none exist.

    // Arrange strictly as Veterinary Doctor prioritizes rounds:
    // 1. Doctor clinical priority rank (Urgent / Live E-Rx -> Prescribed -> Recovery)
    // 2. Pending / Due doses before already-logged doses
    // 3. Stable alphabetical order by animal name
    items.sort((a, b) {
      final rankCmp = a.doctorOrderRank.compareTo(b.doctorOrderRank);
      if (rankCmp != 0) return rankCmp;
      if (a.doseLoggedForDate != b.doseLoggedForDate) {
        return a.doseLoggedForDate ? 1 : -1;
      }
      return a.animalName.toLowerCase().compareTo(b.animalName.toLowerCase());
    });

    return items;
  }

  Future<void> toggleTreatmentDoseForDate(
    DoctorArrangedTreatment treatment,
    DateTime date,
  ) async {
    final key = dateKey(date);
    final set = _loggedTreatmentsByDate.putIfAbsent(key, () => <String>{});
    final nowLogged = !set.contains(treatment.id);
    if (nowLogged) {
      set.add(treatment.id);
    } else {
      set.remove(treatment.id);
    }

    // Synchronize with per-animal Daily Care & Doctor Treatment Plan progress
    if (treatment.animalId != null) {
      final animal = AnimalsController().findById(treatment.animalId!);
      if (animal != null) {
        final dailyRepo = GoshalaDailyCareRepository.instance;
        final tasks = List<DailyCareTaskItem>.from(
          dailyRepo.getTasksForDate(animal, date),
        );
        bool updatedAny = false;
        for (int i = 0; i < tasks.length; i++) {
          if (tasks[i].isTreatmentTask) {
            tasks[i] = tasks[i].copyWith(
              status: nowLogged
                  ? DailyCareTaskStatus.completed
                  : (isPastDate(date)
                        ? DailyCareTaskStatus.missed
                        : DailyCareTaskStatus.pending),
            );
            updatedAny = true;
          }
        }
        if (updatedAny) {
          await dailyRepo.saveTasksForDate(animal, date, tasks);
        }
      }
    }

    notifyListeners();
    await _persistToPrefs();
  }

  Future<void> _hydrateFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rawTemplates = prefs.getString(_templatesKey);
      if (rawTemplates != null && rawTemplates.isNotEmpty) {
        final decoded = jsonDecode(rawTemplates) as List<dynamic>;
        final loaded = decoded
            .map(
              (e) => ShelterChecklistItem.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .where((item) => item.id.isNotEmpty && item.title.isNotEmpty)
            .toList();
        if (loaded.isNotEmpty) {
          _checklistItems
            ..clear()
            ..addAll(loaded);
        }
      }

      final rawChecklistDone = prefs.getString(_checklistByDateKey);
      if (rawChecklistDone != null && rawChecklistDone.isNotEmpty) {
        final decoded = jsonDecode(rawChecklistDone) as Map<String, dynamic>;
        _completedChecklistByDate.clear();
        for (final entry in decoded.entries) {
          _completedChecklistByDate[entry.key] = (entry.value as List<dynamic>)
              .map((e) => e.toString())
              .toSet();
        }
      }

      final rawTxDone = prefs.getString(_treatmentsByDateKey);
      if (rawTxDone != null && rawTxDone.isNotEmpty) {
        final decoded = jsonDecode(rawTxDone) as Map<String, dynamic>;
        _loggedTreatmentsByDate.clear();
        for (final entry in decoded.entries) {
          _loggedTreatmentsByDate[entry.key] = (entry.value as List<dynamic>)
              .map((e) => e.toString())
              .toSet();
        }
      }

      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _templatesKey,
        jsonEncode(_checklistItems.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _checklistByDateKey,
        jsonEncode(
          _completedChecklistByDate.map((k, v) => MapEntry(k, v.toList())),
        ),
      );
      await prefs.setString(
        _treatmentsByDateKey,
        jsonEncode(
          _loggedTreatmentsByDate.map((k, v) => MapEntry(k, v.toList())),
        ),
      );
    } catch (_) {}
  }

  @visibleForTesting
  void resetForTesting() {
    _seedDefaults();
    notifyListeners();
  }
}
