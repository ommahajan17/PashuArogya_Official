import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Model/animals/animal.dart';
import '../../Model/animals/farmer_buyer.dart';
import '../../Services/backend_animal_repository.dart';
import '../../Services/backend_api_client.dart';

class AnimalsController extends ChangeNotifier {
  static final AnimalsController _instance = AnimalsController._internal();
  factory AnimalsController() => _instance;
  AnimalsController._internal() {
    animals.clear();
    _loadCapacity();
  }

  static const _farmCapacityKey = 'pashuarogya_farm_capacity';
  static const _animalsStorageKey = 'pashuarogya_saved_animals_list';
  final BackendAnimalRepository _animalRepository = BackendAnimalRepository();

  bool isLoading = false;
  String? loadError;

  /// Registered herd capacity declared by farmer during registration or farm expansion
  int? _farmCapacity = 5;
  int get farmCapacity => _farmCapacity ?? 5;

  int get healthyCount => animals.where((a) => a.isHealthy).length;
  int get attentionCount => animals.length - healthyCount;

  Future<void> _loadCapacity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_farmCapacityKey);
      if (saved != null && saved > 0) {
        _farmCapacity = saved;
        notifyListeners();
      } else {
        final countStr = prefs.getString('user_livestock_count');
        if (countStr != null) {
          syncFarmCapacity(countStr);
        }
      }
    } catch (_) {}
  }

  Future<void> _persistAnimals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = animals.map((a) => jsonEncode(a.toMap())).toList();
      await prefs.setStringList(_animalsStorageKey, encoded);
    } catch (e) {
      debugPrint('Error persisting animals: $e');
    }
  }

  Future<void> setFarmCapacity(int count, {bool persist = true}) async {
    if (count > 0) {
      _farmCapacity = count;
      notifyListeners();
      if (persist) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt(_farmCapacityKey, count);
          await prefs.setString('user_livestock_count', count.toString());
        } catch (_) {}
      }
    }
  }

  void syncFarmCapacity(String? rawDetails) {
    if (rawDetails == null || rawDetails.trim().isEmpty) return;
    try {
      final match = RegExp(r'\d+').allMatches(rawDetails);
      int total = 0;
      for (final m in match) {
        total += int.tryParse(m.group(0) ?? '0') ?? 0;
      }
      if (total > 0) {
        setFarmCapacity(total, persist: true);
      }
    } catch (_) {}
  }

  void clearSession() {
    animals.clear();
    loadError = null;
    isLoading = false;
    notifyListeners();
  }

  Future<void> refreshFromBackend() async {
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final remote = await _animalRepository.list();
      animals
        ..clear()
        ..addAll(remote);
    } on BackendApiException catch (error) {
      loadError = error.message;
    } on Object {
      loadError = 'Animal records could not be loaded. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  final List<Animal> animals = [
    Animal(
      id: 'PA-COW-000124',
      name: 'Gauri',
      species: 'Cow',
      breed: 'Gir Cow',
      age: '3 years',
      gender: 'Female',
      tagNumber: 'MH-12-84920',
      status: 'Healthy',
      lastVaccine: 'FMD • Administered',
      lastDeworming: 'Albendazole • Up to date',
      dailyMilk: 10.0,
      calvingCount: 2,
      calvesRecords:
          'Calf 1: Female (Ganga, 18 mos), Calf 2: Male (Bhim, 4 mos)',
      lactationStage: 'Milking',
      pregnancyStatus: 'Non-Pregnant',
      notes: 'High yielding Gir breed cow with excellent mothering traits.',
      activities: [
        const AnimalActivity(
          title: 'Vaccination — FMD • Administered',
          date: 'Recent Record',
          status: 'Completed',
          type: ActivityType.vaccine,
        ),
        const AnimalActivity(
          title: 'Deworming — Albendazole • Up to date',
          date: 'Logged in Passport',
          status: 'Recorded',
          type: ActivityType.deworming,
        ),
        const AnimalActivity(
          title: 'Calving — Delivered healthy female calf (Ganga)',
          date: '18 months ago',
          status: 'Recorded',
          type: ActivityType.calving,
        ),
        const AnimalActivity(
          title: 'Calving — Delivered healthy male calf (Bhim)',
          date: '4 months ago',
          status: 'Recorded',
          type: ActivityType.calving,
        ),
      ],
    ),
    Animal(
      id: 'PA-BUF-000089',
      name: 'Shyam',
      species: 'Buffalo',
      breed: 'Murrah Buffalo',
      age: '5 years',
      gender: 'Male',
      tagNumber: 'MH-12-11029',
      status: 'Needs Attention',
      lastVaccine: 'HS & BQ • Administered',
      lastDeworming: 'Fenbendazole • Scheduled',
      dailyMilk: 0.0,
      calvingCount: 0,
      calvesRecords: 'Breeding sire / Male bull',
      lactationStage: 'N/A',
      pregnancyStatus: 'N/A',
      notes: 'Pedigree breeding bull with strong immunity profile.',
      activities: [
        const AnimalActivity(
          title: 'Vaccination — HS & BQ • Administered',
          date: 'Recent Record',
          status: 'Completed',
          type: ActivityType.vaccine,
        ),
        const AnimalActivity(
          title: 'Deworming — Fenbendazole • Scheduled',
          date: 'Passport Pending',
          status: 'Scheduled',
          type: ActivityType.deworming,
        ),
      ],
    ),
    Animal(
      id: 'PA-COW-000210',
      name: 'Laxmi',
      species: 'Cow',
      breed: 'Sahiwal Cross',
      age: '2 years',
      gender: 'Female',
      tagNumber: 'MH-12-99432',
      status: 'Healthy',
      lastVaccine: 'Anthrax • Administered',
      lastDeworming: 'Ivermectin • Up to date',
      dailyMilk: 8.5,
      calvingCount: 1,
      calvesRecords: 'Calf 1: Female (Radha, 5 mos, Healthy)',
      lactationStage: 'Milking',
      pregnancyStatus: 'Non-Pregnant',
      notes:
          'First-calver Sahiwal cross cow with 8.5 L/day average milk yield.',
      activities: [
        const AnimalActivity(
          title: 'Vaccination — Anthrax • Administered',
          date: 'Recent Record',
          status: 'Completed',
          type: ActivityType.vaccine,
        ),
        const AnimalActivity(
          title: 'Deworming — Ivermectin • Up to date',
          date: 'Logged in Passport',
          status: 'Recorded',
          type: ActivityType.deworming,
        ),
        const AnimalActivity(
          title: 'Calving — Delivered female calf (Radha)',
          date: '5 months ago',
          status: 'Recorded',
          type: ActivityType.calving,
        ),
      ],
    ),
  ];

  Animal? get defaultAnimal => animals.isNotEmpty ? animals.first : null;

  Animal? findByName(String name) {
    try {
      return animals.firstWhere(
        (a) => a.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return animals.isNotEmpty ? animals.first : null;
    }
  }

  Animal? findById(String id) {
    try {
      return animals.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Animal> createOnBackend(Animal animal) async {
    final created = await _animalRepository.create(animal);
    animals.insert(0, created);
    notifyListeners();
    final tag = animal.tagNumber?.trim();
    if (tag != null && tag.isNotEmpty) {
      try {
        await _animalRepository.addIdentifier(
          animal: created,
          type: 'EAR_TAG',
          value: tag,
          primary: true,
        );
      } on Object {
        await refreshFromBackend();
        throw const BackendApiException(
          code: 'ANIMAL_CREATED_IDENTIFIER_FAILED',
          message: 'The animal was created, but its ear tag was not saved. Review the animal record before trying again.',
        );
      }
    }
    return created;
  }

  Future<Animal> updateOnBackend(Animal animal) async {
    final updated = await _animalRepository.update(animal);
    final index = animals.indexWhere(
      (item) => item.backendId == updated.backendId,
    );
    if (index >= 0) {
      animals[index] = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<Map<String, Object?>> requestTransfer({
    required Animal animal,
    required String targetMobile,
    String? reason,
  }) {
    return _animalRepository.requestTransferByMobile(
      animal: animal,
      targetMobile: targetMobile,
      reason: reason,
    );
  }

  void add(Animal animal) {
    animals.insert(0, animal);
    // If registered animals exceed initial farm capacity, automatically expand capacity
    if (animals.length > farmCapacity) {
      setFarmCapacity(animals.length, persist: true);
    }
    _persistAnimals();
    notifyListeners();
  }

  void update(Animal updatedAnimal) {
    final index = animals.indexWhere((a) => a.id == updatedAnimal.id);
    if (index != -1) {
      animals[index] = updatedAnimal;
      _persistAnimals();
      notifyListeners();
    }
  }

  void remove(String id) {
    animals.removeWhere((a) => a.id == id);
    _persistAnimals();
    notifyListeners();
  }

  /// Sells and transfers animal to a buyer farmer.
  /// Deducts the animal from the current owner farmer's herd,
  /// and increases the new buyer farmer's cow count with complete medical health reports.
  OwnershipTransferRecord sellAndTransferAnimal({
    required String animalId,
    required String toFarmerId,
    String fromFarmerName = 'Owner Farmer',
    double salePrice = 0.0,
    String? notes,
  }) {
    final animalIndex = animals.indexWhere((a) => a.id == animalId);
    if (animalIndex == -1) {
      throw Exception('Animal with ID "$animalId" not found in owner herd.');
    }
    final targetAnimal = animals[animalIndex];

    // Transfer records to buyer farmer in registry (increases new owner's cow count)
    final transferRecord = FarmerRegistryService().transferAnimal(
      animal: targetAnimal,
      toFarmerId: toFarmerId,
      fromFarmerName: fromFarmerName,
      salePrice: salePrice,
      notes: notes,
    );

    // Deduct from owner farmer's active herd
    animals.removeAt(animalIndex);
    _persistAnimals();
    notifyListeners();

    return transferRecord;
  }

  void addActivity(String animalId, AnimalActivity activity) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newActivities = List<AnimalActivity>.from(current.activities);
      newActivities.insert(0, activity);
      animals[index] = current.copyWith(activities: newActivities);
      _persistAnimals();
      notifyListeners();
    }
  }

  void recordVaccination(
    String animalId, {
    required String vaccineName,
    required String date,
    String nextDue = '6 months',
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final activity = AnimalActivity(
        title: 'Vaccination — $vaccineName',
        date: date,
        status: 'Completed',
        type: ActivityType.vaccine,
      );
      final newActivities = List<AnimalActivity>.from(current.activities)
        ..insert(0, activity);
      animals[index] = current.copyWith(
        lastVaccine: '$vaccineName • Given on $date',
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  void recordDeworming(
    String animalId, {
    required String medicine,
    required String date,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final activity = AnimalActivity(
        title: 'Deworming — $medicine',
        date: date,
        status: 'Recorded',
        type: ActivityType.deworming,
      );
      final newActivities = List<AnimalActivity>.from(current.activities)
        ..insert(0, activity);
      animals[index] = current.copyWith(
        lastDeworming: '$medicine • Given on $date',
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  void recordMilk(
    String animalId, {
    required double morningYield,
    required double eveningYield,
    required String date,
    double? fatPercent,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final total = morningYield + eveningYield;
      final activity = AnimalActivity(
        title:
            'Daily Milk Log — ${total.toStringAsFixed(1)} L (M: $morningYield L, E: $eveningYield L${fatPercent != null ? ', Fat: $fatPercent%' : ''})',
        date: date,
        status: 'Logged',
        type: ActivityType.milk,
      );
      final newActivities = List<AnimalActivity>.from(current.activities)
        ..insert(0, activity);
      animals[index] = current.copyWith(
        dailyMilk: total,
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  void recordCalving(
    String animalId, {
    required String calfGender,
    required String calfName,
    required String date,
    String? calfHealth = 'Healthy',
    String? notes,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newCount = current.calvingCount + 1;
      final calfEntry =
          'Calf $newCount: $calfGender ($calfName, Born: $date, $calfHealth)';
      final updatedCalves =
          current.calvesRecords == 'No calves recorded' ||
              current.calvesRecords.isEmpty
          ? calfEntry
          : '${current.calvesRecords}; $calfEntry';

      final activity = AnimalActivity(
        title: 'New Calving Birth — $calfName ($calfGender calf, $calfHealth)',
        date: date,
        status: 'Recorded',
        type: ActivityType.calving,
      );
      final newActivities = List<AnimalActivity>.from(current.activities)
        ..insert(0, activity);
      animals[index] = current.copyWith(
        calvingCount: newCount,
        calvesRecords: updatedCalves,
        lactationStage: 'Milking',
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  void recordVeterinaryCheckup(
    String animalId, {
    required String doctorName,
    required String diagnosis,
    required String treatment,
    required String symptoms,
    required String date,
    String? doctorRegNo,
    String? clinicOrHospital,
    String? followUpDate,
    String? notes,
    String animalStatus = 'Healthy',
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final recordId =
          'VR-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
      final vetRecord = VetHealthRecord(
        id: recordId,
        doctorName: doctorName,
        doctorRegNo: doctorRegNo,
        clinicOrHospital: clinicOrHospital,
        date: date,
        diagnosis: diagnosis,
        symptoms: symptoms,
        treatment: treatment,
        followUpDate: followUpDate,
        notes: notes,
        isVerifiedByVet: true,
      );

      final newVetRecords = List<VetHealthRecord>.from(current.vetRecords)
        ..insert(0, vetRecord);
      final activity = AnimalActivity(
        title: 'Doctor Rx: $diagnosis • $doctorName',
        date: date,
        status: 'Doctor Verified',
        type: ActivityType.vetRecord,
      );
      final newActivities = List<AnimalActivity>.from(current.activities)
        ..insert(0, activity);

      animals[index] = current.copyWith(
        status: animalStatus,
        vetRecords: newVetRecords,
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  /// Updates an existing veterinary medical checkup record
  void updateVeterinaryCheckup(
    String animalId,
    VetHealthRecord updatedRecord, {
    String? animalStatus,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newVetRecords = current.vetRecords.map((vr) {
        return vr.id == updatedRecord.id ? updatedRecord : vr;
      }).toList();

      // Also sync corresponding vet record activity if present
      final newActivities = current.activities.map((act) {
        if (act.type == ActivityType.vetRecord &&
            act.title.contains(updatedRecord.doctorName)) {
          return AnimalActivity(
            title:
                'Doctor Rx: ${updatedRecord.diagnosis} • ${updatedRecord.doctorName}',
            date: updatedRecord.date,
            status: 'Doctor Verified',
            type: ActivityType.vetRecord,
          );
        }
        return act;
      }).toList();

      animals[index] = current.copyWith(
        status: animalStatus ?? current.status,
        vetRecords: newVetRecords,
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  /// Deletes a veterinary medical checkup record
  void deleteVeterinaryCheckup(String animalId, String recordId) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final target = current.vetRecords.firstWhere(
        (vr) => vr.id == recordId,
        orElse: () => const VetHealthRecord(
          id: '',
          doctorName: '',
          date: '',
          diagnosis: '',
          symptoms: '',
          treatment: '',
        ),
      );

      final newVetRecords = current.vetRecords
          .where((vr) => vr.id != recordId)
          .toList();

      // Clean up corresponding activity if any
      final newActivities = current.activities.where((act) {
        if (act.type == ActivityType.vetRecord &&
            target.id.isNotEmpty &&
            act.title.contains(target.diagnosis)) {
          return false;
        }
        return true;
      }).toList();

      animals[index] = current.copyWith(
        vetRecords: newVetRecords,
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  /// Updates an existing vaccination medical record
  void updateVaccination(
    String animalId, {
    required int activityIndex,
    required String vaccineName,
    required String date,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newActivities = List<AnimalActivity>.from(current.activities);
      if (activityIndex >= 0 && activityIndex < newActivities.length) {
        newActivities[activityIndex] = AnimalActivity(
          title: 'Vaccination — $vaccineName',
          date: date,
          status: 'Completed',
          type: ActivityType.vaccine,
        );
      }
      animals[index] = current.copyWith(
        lastVaccine: '$vaccineName • Given on $date',
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  /// Updates an existing deworming medical record
  void updateDeworming(
    String animalId, {
    required int activityIndex,
    required String medicine,
    required String date,
  }) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newActivities = List<AnimalActivity>.from(current.activities);
      if (activityIndex >= 0 && activityIndex < newActivities.length) {
        newActivities[activityIndex] = AnimalActivity(
          title: 'Deworming — $medicine',
          date: date,
          status: 'Recorded',
          type: ActivityType.deworming,
        );
      }
      animals[index] = current.copyWith(
        lastDeworming: '$medicine • Given on $date',
        activities: newActivities,
      );
      _persistAnimals();
      notifyListeners();
    }
  }

  /// Deletes a clinical medical activity record (vaccination, deworming, or checkup)
  void deleteActivity(String animalId, int activityIndex) {
    final index = animals.indexWhere((a) => a.id == animalId);
    if (index != -1) {
      final current = animals[index];
      final newActivities = List<AnimalActivity>.from(current.activities);
      if (activityIndex >= 0 && activityIndex < newActivities.length) {
        final removed = newActivities.removeAt(activityIndex);
        String? newLastVaccine = current.lastVaccine;
        String? newLastDeworming = current.lastDeworming;

        if (removed.type == ActivityType.vaccine) {
          final nextVac = newActivities
              .where((a) => a.type == ActivityType.vaccine)
              .firstOrNull;
          newLastVaccine = nextVac != null ? nextVac.title : 'None recorded';
        } else if (removed.type == ActivityType.deworming) {
          final nextDew = newActivities
              .where((a) => a.type == ActivityType.deworming)
              .firstOrNull;
          newLastDeworming = nextDew != null ? nextDew.title : 'None recorded';
        }

        animals[index] = current.copyWith(
          activities: newActivities,
          lastVaccine: newLastVaccine,
          lastDeworming: newLastDeworming,
        );
        _persistAnimals();
        notifyListeners();
      }
    }
  }
}
