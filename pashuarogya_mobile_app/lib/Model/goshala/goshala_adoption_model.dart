import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Services/goshala_notification_service.dart';

/// Farmer-submitted adoption request arriving in the Goshala's Adoption -> Requests section
/// (and synchronized with GoshalaRequestsScreen).
class GoshalaAdoptionRequest {
  GoshalaAdoptionRequest({
    required this.id,
    this.animalId,
    required this.animalName,
    required this.species,
    required this.breed,
    required this.age,
    this.photoUrl,
    required this.farmerName,
    required this.farmerVillage,
    required this.farmerPhone,
    required this.farmDetails,
    required this.reason,
    required this.requestedAtLabel,
    this.isVerifiedFarmer = true,
    this.status = 'Pending',
  });

  final String id;
  final String? animalId;
  final String animalName;
  final String species;
  final String breed;
  final String age;
  final String? photoUrl;
  final String farmerName;
  final String farmerVillage;
  final String farmerPhone;
  final String farmDetails;
  final String reason;
  final String requestedAtLabel;
  final bool isVerifiedFarmer;
  String status; // 'Pending', 'Approved', 'Rejected'

  bool get isPending => status == 'Pending';
  bool get isApproved => status == 'Approved';
  bool get isRejected => status == 'Rejected';

  String get animalDisplayTitle => '$animalName — $breed ($age)';

  GoshalaAdoptionRequest copyWith({
    String? status,
  }) {
    return GoshalaAdoptionRequest(
      id: id,
      animalId: animalId,
      animalName: animalName,
      species: species,
      breed: breed,
      age: age,
      photoUrl: photoUrl,
      farmerName: farmerName,
      farmerVillage: farmerVillage,
      farmerPhone: farmerPhone,
      farmDetails: farmDetails,
      reason: reason,
      requestedAtLabel: requestedAtLabel,
      isVerifiedFarmer: isVerifiedFarmer,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'animalName': animalName,
        'species': species,
        'breed': breed,
        'age': age,
        'photoUrl': photoUrl,
        'farmerName': farmerName,
        'farmerVillage': farmerVillage,
        'farmerPhone': farmerPhone,
        'farmDetails': farmDetails,
        'reason': reason,
        'requestedAtLabel': requestedAtLabel,
        'isVerifiedFarmer': isVerifiedFarmer,
        'status': status,
      };

  factory GoshalaAdoptionRequest.fromJson(Map<String, dynamic> json) {
    return GoshalaAdoptionRequest(
      id: json['id']?.toString() ?? 'ADP-REQ-000',
      animalId: json['animalId']?.toString(),
      animalName: json['animalName']?.toString() ?? 'Animal',
      species: json['species']?.toString() ?? 'Cow',
      breed: json['breed']?.toString() ?? 'Indigenous',
      age: json['age']?.toString() ?? '2 years',
      photoUrl: json['photoUrl']?.toString(),
      farmerName: json['farmerName']?.toString() ?? 'Farmer',
      farmerVillage: json['farmerVillage']?.toString() ?? 'Pune',
      farmerPhone: json['farmerPhone']?.toString() ?? '+91 98000 00000',
      farmDetails: json['farmDetails']?.toString() ?? 'Verified Farmer',
      reason: json['reason']?.toString() ?? '',
      requestedAtLabel: json['requestedAtLabel']?.toString() ?? 'Today',
      isVerifiedFarmer: json['isVerifiedFarmer'] != false,
      status: json['status']?.toString() ?? 'Pending',
    );
  }
}

/// Completed adoption record maintained in the Adoption -> History section.
class GoshalaAdoptedHistoryRecord {
  GoshalaAdoptedHistoryRecord({
    required this.id,
    required this.certificateId,
    this.animalId,
    required this.animalName,
    required this.species,
    required this.breed,
    required this.age,
    this.photoUrl,
    required this.adopterName,
    required this.adopterVillage,
    required this.adopterPhone,
    required this.adoptedDateLabel,
    required this.welfareFollowUpStatus,
    required this.notes,
  });

  final String id;
  final String certificateId;
  final String? animalId;
  final String animalName;
  final String species;
  final String breed;
  final String age;
  final String? photoUrl;
  final String adopterName;
  final String adopterVillage;
  final String adopterPhone;
  final String adoptedDateLabel;
  final String welfareFollowUpStatus;
  final String notes;

  GoshalaAdoptedHistoryRecord copyWith({
    String? welfareFollowUpStatus,
    String? notes,
  }) {
    return GoshalaAdoptedHistoryRecord(
      id: id,
      certificateId: certificateId,
      animalId: animalId,
      animalName: animalName,
      species: species,
      breed: breed,
      age: age,
      photoUrl: photoUrl,
      adopterName: adopterName,
      adopterVillage: adopterVillage,
      adopterPhone: adopterPhone,
      adoptedDateLabel: adoptedDateLabel,
      welfareFollowUpStatus:
          welfareFollowUpStatus ?? this.welfareFollowUpStatus,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'certificateId': certificateId,
        'animalId': animalId,
        'animalName': animalName,
        'species': species,
        'breed': breed,
        'age': age,
        'photoUrl': photoUrl,
        'adopterName': adopterName,
        'adopterVillage': adopterVillage,
        'adopterPhone': adopterPhone,
        'adoptedDateLabel': adoptedDateLabel,
        'welfareFollowUpStatus': welfareFollowUpStatus,
        'notes': notes,
      };

  factory GoshalaAdoptedHistoryRecord.fromJson(Map<String, dynamic> json) {
    return GoshalaAdoptedHistoryRecord(
      id: json['id']?.toString() ?? 'ADP-HIST-000',
      certificateId: json['certificateId']?.toString() ?? 'GSH-ADP-2026-000',
      animalId: json['animalId']?.toString(),
      animalName: json['animalName']?.toString() ?? 'Animal',
      species: json['species']?.toString() ?? 'Cow',
      breed: json['breed']?.toString() ?? 'Indigenous',
      age: json['age']?.toString() ?? '3 years',
      photoUrl: json['photoUrl']?.toString(),
      adopterName: json['adopterName']?.toString() ?? 'Verified Farmer',
      adopterVillage: json['adopterVillage']?.toString() ?? 'Pune',
      adopterPhone: json['adopterPhone']?.toString() ?? '+91 98000 00000',
      adoptedDateLabel: json['adoptedDateLabel']?.toString() ?? 'Today',
      welfareFollowUpStatus:
          json['welfareFollowUpStatus']?.toString() ?? 'Follow-up Scheduled',
      notes: json['notes']?.toString() ?? '',
    );
  }
}

/// Shared Adoption & Rehoming repository for Goshala + Farmer adoption requests,
/// live Adoption Ready animals, and permanent Adopted Animals History.
class GoshalaAdoptionRepository extends ChangeNotifier {
  GoshalaAdoptionRepository._() {
    _seedDefaults();
    _loadFromStorage();
  }

  static final GoshalaAdoptionRepository instance =
      GoshalaAdoptionRepository._();

  static const String _requestsStorageKey = 'goshala_adoption_requests_v1';
  static const String _historyStorageKey = 'goshala_adopted_history_v1';

  final List<GoshalaAdoptionRequest> _requests = [];
  final List<GoshalaAdoptedHistoryRecord> _history = [];

  List<GoshalaAdoptionRequest> get requests => List.unmodifiable(_requests);
  List<GoshalaAdoptedHistoryRecord> get history => List.unmodifiable(_history);

  int get pendingRequestCount => _requests.where((r) => r.isPending).length;

  /// True when an animal is marked Ready to Adopt / Adoption Ready
  /// (and not already Adopted).
  static bool isAdoptionReadyStatus(String rawStatus) {
    final s = rawStatus.toLowerCase().trim();
    if (isAdoptedStatus(s)) return false;
    return s.contains('adoption') ||
        s.contains('ready to adopt') ||
        s.contains('ready for adopt');
  }

  /// True when an animal has already been adopted.
  static bool isAdoptedStatus(String rawStatus) {
    final s = rawStatus.toLowerCase().trim();
    return s == 'adopted' || s.startsWith('adopted ');
  }

  static String formatTodayDate() {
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
    return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';
  }

  /// Disabled: shelter animals must come from the authoritative backend only.
  void ensureAdoptionSeedAnimals(AnimalsController controller) {}

  /// Returns all animals from [controller] currently marked as Adoption Ready.
  List<Animal> getAvailableAnimals(AnimalsController controller) {
    return controller.animals
        .where((a) => isAdoptionReadyStatus(a.status))
        .toList();
  }

  /// Returns shelter animals that can still be listed for adoption (Healthy / Recovery).
  List<Animal> getEligibleToMarkForAdoption(AnimalsController controller) {
    return controller.animals
        .where(
          (a) =>
              !isAdoptionReadyStatus(a.status) && !isAdoptedStatus(a.status),
        )
        .toList();
  }

  void _seedDefaults() {
    // Removed hardcoded fake adoption requests & history.
    _requests.clear();
    _history.clear();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reqRaw = prefs.getString(_requestsStorageKey);
      if (reqRaw != null && reqRaw.isNotEmpty) {
        final decoded = jsonDecode(reqRaw) as List<dynamic>;
        _requests
          ..clear()
          ..addAll(
            decoded.map(
              (e) => GoshalaAdoptionRequest.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
      }

      final histRaw = prefs.getString(_historyStorageKey);
      if (histRaw != null && histRaw.isNotEmpty) {
        final decoded = jsonDecode(histRaw) as List<dynamic>;
        _history
          ..clear()
          ..addAll(
            decoded.map(
              (e) => GoshalaAdoptedHistoryRecord.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
      }
      notifyListeners();
    } catch (_) {
      // Keep default seeded records if storage is unavailable
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _requestsStorageKey,
        jsonEncode(_requests.map((r) => r.toJson()).toList()),
      );
      await prefs.setString(
        _historyStorageKey,
        jsonEncode(_history.map((h) => h.toJson()).toList()),
      );
    } catch (_) {
      // Non-fatal persistence failure
    }
  }

  /// Marks an animal as Adoption Ready in [controller] so it appears immediately
  /// under Adoption -> Available and My Animals -> Adoption filter.
  void markAnimalAdoptionReady(
    Animal animal,
    AnimalsController controller, {
    String? adoptionSummary,
  }) {
    final trimmedNote = adoptionSummary?.trim() ?? '';
    final updated = animal.copyWith(
      status: 'Adoption Ready',
      notes: trimmedNote.isNotEmpty ? trimmedNote : animal.notes,
    );
    controller.update(updated);
    controller.addActivity(
      animal.id,
      AnimalActivity(
        title: trimmedNote.isNotEmpty
            ? 'Listed for Adoption — $trimmedNote'
            : 'Status updated to Adoption Ready',
        date: formatTodayDate(),
        status: 'Adoption Ready',
        type: ActivityType.health,
      ),
    );
    notifyListeners();
  }

  /// Removes an animal from active Adoption Ready listings back to Healthy.
  void removeFromAdoption(Animal animal, AnimalsController controller) {
    controller.update(animal.copyWith(status: 'Healthy'));
    controller.addActivity(
      animal.id,
      AnimalActivity(
        title: 'Removed from Adoption Ready listing',
        date: formatTodayDate(),
        status: 'Healthy',
        type: ActivityType.health,
      ),
    );
    notifyListeners();
  }

  /// Submits a new farmer adoption request (callable from Farmer Goshala view
  /// or when recording an incoming farmer inquiry).
  Future<GoshalaAdoptionRequest> submitFarmerAdoptionRequest({
    required Animal animal,
    required String farmerName,
    required String farmerVillage,
    required String farmerPhone,
    required String farmDetails,
    required String reason,
    bool isVerifiedFarmer = true,
  }) async {
    var seq = 3000 + (_requests.length * 7) +
        (DateTime.now().microsecondsSinceEpoch % 6000);
    while (_requests.any((r) => r.id == 'REQ-$seq')) {
      seq++;
    }
    final req = GoshalaAdoptionRequest(
      id: 'REQ-$seq',
      animalId: animal.id,
      animalName: animal.name,
      species: animal.species,
      breed: animal.breed,
      age: animal.age,
      photoUrl: animal.photoUrl,
      farmerName: farmerName.trim().isEmpty ? 'Verified Farmer' : farmerName.trim(),
      farmerVillage: farmerVillage.trim().isEmpty ? 'Pune' : farmerVillage.trim(),
      farmerPhone: farmerPhone.trim().isEmpty ? '+91 98000 00000' : farmerPhone.trim(),
      farmDetails: farmDetails.trim().isEmpty
          ? 'Verified Farmer Application'
          : farmDetails.trim(),
      reason: reason.trim().isEmpty
          ? 'Applied to adopt ${animal.name} with assured clean shelter and veterinary care.'
          : reason.trim(),
      requestedAtLabel: 'Just now',
      isVerifiedFarmer: isVerifiedFarmer,
      status: 'Pending',
    );
    _requests.insert(0, req);
    await _persist();
    notifyListeners();
    await GoshalaNotificationService.instance.notifyAdoptionRequest(
      farmerName: req.farmerName,
      animalName: req.animalName,
      village: req.farmerVillage,
      requestId: req.id,
    );
    return req;
  }

  /// Approves a farmer adoption request:
  /// 1. Marks request Approved
  /// 2. Updates matching herd animal status to "Adopted" (removing it from Available)
  /// 3. Records a permanent adopted history entry in History
  Future<GoshalaAdoptedHistoryRecord> approveRequest(
    GoshalaAdoptionRequest request,
    AnimalsController controller,
  ) async {
    final idx = _requests.indexWhere((r) => r.id == request.id);
    if (idx != -1) {
      _requests[idx].status = 'Approved';
    }

    // Find and update matching animal in herd if present
    Animal? matched;
    for (final a in controller.animals) {
      if ((request.animalId != null && a.id == request.animalId) ||
          a.name.toLowerCase() == request.animalName.toLowerCase()) {
        matched = a;
        break;
      }
    }
    if (matched != null) {
      controller.update(matched.copyWith(status: 'Adopted'));
      controller.addActivity(
        matched.id,
        AnimalActivity(
          title: 'Adopted by ${request.farmerName} (${request.farmerVillage})',
          date: formatTodayDate(),
          status: 'Adopted',
          type: ActivityType.health,
        ),
      );
    }

    final seq = (80 + _history.length).toString().padLeft(3, '0');
    final record = GoshalaAdoptedHistoryRecord(
      id: 'ADP-HIST-${DateTime.now().millisecondsSinceEpoch}',
      certificateId: 'GSH-ADP-${DateTime.now().year}-$seq',
      animalId: matched?.id ?? request.animalId,
      animalName: request.animalName,
      species: request.species,
      breed: request.breed,
      age: request.age,
      photoUrl: matched?.photoUrl ?? request.photoUrl,
      adopterName: request.farmerName,
      adopterVillage: request.farmerVillage,
      adopterPhone: request.farmerPhone,
      adoptedDateLabel: formatTodayDate(),
      welfareFollowUpStatus: '30-Day Follow-up Scheduled',
      notes:
          'Approved farmer adoption request (${request.id}). ${request.reason}',
    );

    _history.insert(0, record);
    await _persist();
    notifyListeners();
    return record;
  }

  /// Rejects a farmer adoption request and persists the decision.
  Future<void> rejectRequest(GoshalaAdoptionRequest request) async {
    final idx = _requests.indexWhere((r) => r.id == request.id);
    if (idx != -1) {
      _requests[idx].status = 'Rejected';
    }
    await _persist();
    notifyListeners();
  }

  /// Directly records an adoption handover for an Available animal (from View sheet),
  /// moving it out of Available and into Adopted History.
  Future<GoshalaAdoptedHistoryRecord> completeDirectAdoption({
    required Animal animal,
    required String adopterName,
    required String adopterVillage,
    required String adopterPhone,
    required String notes,
    required AnimalsController controller,
  }) async {
    controller.update(animal.copyWith(status: 'Adopted'));
    controller.addActivity(
      animal.id,
      AnimalActivity(
        title: 'Adopted by $adopterName ($adopterVillage)',
        date: formatTodayDate(),
        status: 'Adopted',
        type: ActivityType.health,
      ),
    );

    // Also mark any pending requests for this exact animal as Approved/Closed cleanly
    for (final req in _requests) {
      if (req.isPending &&
          (req.animalId == animal.id ||
              req.animalName.toLowerCase() == animal.name.toLowerCase())) {
        req.status = 'Approved';
      }
    }

    final seq = (80 + _history.length).toString().padLeft(3, '0');
    final record = GoshalaAdoptedHistoryRecord(
      id: 'ADP-HIST-${DateTime.now().millisecondsSinceEpoch}',
      certificateId: 'GSH-ADP-${DateTime.now().year}-$seq',
      animalId: animal.id,
      animalName: animal.name,
      species: animal.species,
      breed: animal.breed,
      age: animal.age,
      photoUrl: animal.photoUrl,
      adopterName: adopterName.trim(),
      adopterVillage: adopterVillage.trim(),
      adopterPhone: adopterPhone.trim(),
      adoptedDateLabel: formatTodayDate(),
      welfareFollowUpStatus: '30-Day Follow-up Scheduled',
      notes: notes.trim().isEmpty
          ? 'Verified direct adoption handover with health & vaccination records.'
          : notes.trim(),
    );

    _history.insert(0, record);
    await _persist();
    notifyListeners();
    return record;
  }

  /// Marks a history entry's post-adoption welfare follow-up check as completed/verified.
  Future<void> markHistoryFollowUpVerified(String historyId) async {
    final idx = _history.indexWhere((h) => h.id == historyId);
    if (idx == -1) return;
    _history[idx] = _history[idx].copyWith(
      welfareFollowUpStatus: '30-Day Welfare Check Verified',
    );
    await _persist();
    notifyListeners();
  }

  /// Resets in-memory state for deterministic widget tests.
  @visibleForTesting
  void resetForTesting() {
    _seedDefaults();
    notifyListeners();
  }
}
