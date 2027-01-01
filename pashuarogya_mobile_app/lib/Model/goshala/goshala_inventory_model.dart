import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Services/backend_goshala_repository.dart';
import '../../Services/goshala_notification_service.dart';

/// Persisted Food & Medicine stock state for the Goshala Shelter Capacity card.
/// Color thresholds strictly follow:
/// - > 60%  : Green  (#16A34A)
/// - 30–60% : Yellow (#EAB308)
/// - < 30%  : Red    (#DC2626)
class GoshalaInventoryRepository extends ChangeNotifier {
  GoshalaInventoryRepository._() {
    _loadFromStorage();
  }

  static final GoshalaInventoryRepository instance =
      GoshalaInventoryRepository._();

  static const String _shelterCapacityKey = 'goshala_shelter_capacity_v1';
  static const String _foodAvailableKey = 'goshala_food_available_kg_v1';
  static const String _foodCapacityKey = 'goshala_food_capacity_kg_v1';
  static const String _medAvailableKey = 'goshala_med_available_units_v1';
  static const String _medCapacityKey = 'goshala_med_capacity_units_v1';

  static const Color greenBarColor = Color(0xFF16A34A);
  static const Color yellowBarColor = Color(0xFFEAB308);
  static const Color redBarColor = Color(0xFFDC2626);

  // Defaults start at 0 until synced from the authoritative backend.
  int _shelterCapacity = 0;
  int _foodAvailableKg = 0;
  int _foodCapacityKg = 0;
  int _medicineAvailableUnits = 0;
  int _medicineCapacityUnits = 0;

  int get shelterCapacity => _shelterCapacity;
  int get foodAvailableKg => _foodAvailableKg;
  int get foodCapacityKg => _foodCapacityKg;
  int get medicineAvailableUnits => _medicineAvailableUnits;
  int get medicineCapacityUnits => _medicineCapacityUnits;

  double get foodPercent => _foodCapacityKg <= 0
      ? 0.0
      : (_foodAvailableKg / _foodCapacityKg * 100).clamp(0.0, 100.0);

  double get medicinePercent => _medicineCapacityUnits <= 0
      ? 0.0
      : (_medicineAvailableUnits / _medicineCapacityUnits * 100)
          .clamp(0.0, 100.0);

  int get foodPercentInt => foodPercent.round();
  int get medicinePercentInt => medicinePercent.round();

  /// Returns Green (>60%), Yellow (30%..60%), or Red (<30%).
  static Color colorForPercentage(double percent) {
    if (percent > 60.0) return greenBarColor;
    if (percent >= 30.0) return yellowBarColor;
    return redBarColor;
  }

  /// Legible text color matching the bar color in light/dark mode.
  static Color textColorForPercentage(double percent, {required bool isDark}) {
    if (percent > 60.0) {
      return isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);
    }
    if (percent >= 30.0) {
      return isDark ? const Color(0xFFFACC15) : const Color(0xFFA16207);
    }
    return isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
  }

  static String statusLabelForPercentage(double percent) {
    if (percent > 60.0) return 'Good Stock';
    if (percent >= 30.0) return 'Moderate';
    return 'Low — Restock Now';
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sCap = prefs.getInt(_shelterCapacityKey);
      final fAvail = prefs.getInt(_foodAvailableKey);
      final fCap = prefs.getInt(_foodCapacityKey);
      final mAvail = prefs.getInt(_medAvailableKey);
      final mCap = prefs.getInt(_medCapacityKey);
      if (sCap != null && sCap > 0) {
        _shelterCapacity = sCap;
      }
      if (fAvail != null && fCap != null && fCap > 0) {
        _foodAvailableKg = fAvail.clamp(0, fCap);
        _foodCapacityKg = fCap;
      }
      if (mAvail != null && mCap != null && mCap > 0) {
        _medicineAvailableUnits = mAvail.clamp(0, mCap);
        _medicineCapacityUnits = mCap;
      }
      notifyListeners();
    } catch (_) {
      // Keep default stock values
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_shelterCapacityKey, _shelterCapacity);
      await prefs.setInt(_foodAvailableKey, _foodAvailableKg);
      await prefs.setInt(_foodCapacityKey, _foodCapacityKg);
      await prefs.setInt(_medAvailableKey, _medicineAvailableUnits);
      await prefs.setInt(_medCapacityKey, _medicineCapacityUnits);
    } catch (_) {
      // Non-fatal persistence failure
    }
  }

  Future<void> updateShelterCapacity(int capacityAnimals) async {
    _shelterCapacity = capacityAnimals <= 0 ? 50 : capacityAnimals;
    await _persist();
    notifyListeners();
  }

  Future<void> updateFoodStock({
    required int availableKg,
    required int capacityKg,
  }) async {
    final safeCap = capacityKg <= 0 ? 100 : capacityKg;
    _foodCapacityKg = safeCap;
    _foodAvailableKg = availableKg.clamp(0, safeCap);
    await _persist();
    notifyListeners();

    if (foodPercent < 30.0) {
      await GoshalaNotificationService.instance.notifySupplyShortage(
        isFood: true,
        percent: foodPercentInt,
        quantitySummary: '$_foodAvailableKg / $_foodCapacityKg kg',
      );
    }
  }

  Future<void> updateMedicineStock({
    required int availableUnits,
    required int capacityUnits,
  }) async {
    final safeCap = capacityUnits <= 0 ? 50 : capacityUnits;
    _medicineCapacityUnits = safeCap;
    _medicineAvailableUnits = availableUnits.clamp(0, safeCap);
    await _persist();
    notifyListeners();

    if (medicinePercent < 30.0) {
      await GoshalaNotificationService.instance.notifySupplyShortage(
        isFood: false,
        percent: medicinePercentInt,
        quantitySummary: '$_medicineAvailableUnits / $_medicineCapacityUnits units',
      );
    }
  }

  /// Loads authoritative shelter inventory from Spring Boot.
  Future<void> syncFromBackend({BackendGoshalaRepository? repository}) async {
    final repo = repository ?? BackendGoshalaRepository();
    final data = await repo.getInventory();
    final sCap = (data['shelterCapacity'] as num?)?.toInt();
    final fAvail = (data['foodAvailableKg'] as num?)?.toInt();
    final fCap = (data['foodCapacityKg'] as num?)?.toInt();
    final mAvail = (data['medicineAvailableUnits'] as num?)?.toInt();
    final mCap = (data['medicineCapacityUnits'] as num?)?.toInt();
    if (sCap != null && sCap > 0) _shelterCapacity = sCap;
    if (fCap != null && fCap > 0) {
      _foodCapacityKg = fCap;
      _foodAvailableKg = (fAvail ?? 0).clamp(0, fCap);
    }
    if (mCap != null && mCap > 0) {
      _medicineCapacityUnits = mCap;
      _medicineAvailableUnits = (mAvail ?? 0).clamp(0, mCap);
    }
    await _persist();
    notifyListeners();
  }

  /// Persists updated shelter inventory to Spring Boot first, then updates local cache.
  Future<void> saveToBackend({
    required int foodAvailableKg,
    required int foodCapacityKg,
    required int medicineAvailableUnits,
    required int medicineCapacityUnits,
    BackendGoshalaRepository? repository,
  }) async {
    final repo = repository ?? BackendGoshalaRepository();
    await repo.updateInventory(
      foodAvailableKg: foodAvailableKg,
      foodCapacityKg: foodCapacityKg,
      medicineAvailableUnits: medicineAvailableUnits,
      medicineCapacityUnits: medicineCapacityUnits,
    );
    await updateFoodStock(availableKg: foodAvailableKg, capacityKg: foodCapacityKg);
    await updateMedicineStock(
      availableUnits: medicineAvailableUnits,
      capacityUnits: medicineCapacityUnits,
    );
  }

  Future<void> restockFood({int addKg = 300}) async {
    _foodAvailableKg = (_foodAvailableKg + addKg).clamp(0, _foodCapacityKg);
    await _persist();
    notifyListeners();
  }

  Future<void> restockMedicine({int addUnits = 40}) async {
    _medicineAvailableUnits =
        (_medicineAvailableUnits + addUnits).clamp(0, _medicineCapacityUnits);
    await _persist();
    notifyListeners();
  }

  @visibleForTesting
  void resetForTesting() {
    _shelterCapacity = 200;
    _foodAvailableKg = 1440;
    _foodCapacityKg = 2000;
    _medicineAvailableUnits = 90;
    _medicineCapacityUnits = 200;
    notifyListeners();
  }
}
