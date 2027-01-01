import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Controller/animals/animals_controller.dart';
import '../../Model/animals/animal.dart';
import '../../Services/goshala_notification_service.dart';

enum GoshalaTransferDirection { outgoing, incoming }

/// Snapshot of a single animal included in a Goshala transfer.
class GoshalaTransferAnimalEntry {
  const GoshalaTransferAnimalEntry({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    this.gender = 'Female',
    this.status = 'Healthy',
    this.photoUrl,
  });

  final String id;
  final String name;
  final String species;
  final String breed;
  final String age;
  final String gender;
  final String status;
  final String? photoUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'age': age,
        'gender': gender,
        'status': status,
        'photoUrl': photoUrl,
      };

  factory GoshalaTransferAnimalEntry.fromJson(Map<String, dynamic> json) {
    return GoshalaTransferAnimalEntry(
      id: json['id']?.toString() ?? 'TRF-ANI-0',
      name: json['name']?.toString() ?? 'Animal',
      species: json['species']?.toString() ?? 'Cow',
      breed: json['breed']?.toString() ?? 'Indigenous',
      age: json['age']?.toString() ?? '2 years',
      gender: json['gender']?.toString() ?? 'Female',
      status: json['status']?.toString() ?? 'Healthy',
      photoUrl: json['photoUrl']?.toString(),
    );
  }

  factory GoshalaTransferAnimalEntry.fromAnimal(Animal a) {
    return GoshalaTransferAnimalEntry(
      id: a.id,
      name: a.name,
      species: a.species,
      breed: a.breed,
      age: a.age,
      gender: a.gender,
      status: a.status,
      photoUrl: a.photoUrl,
    );
  }
}

/// Complete record of an Outgoing, Incoming, or Historical Goshala transfer.
class GoshalaTransferRecord {
  GoshalaTransferRecord({
    required this.id,
    required this.certificateId,
    required this.direction,
    required this.partnerName,
    required this.partnerLocation,
    required this.partnerPhone,
    required this.animals,
    required this.status,
    required this.dateLabel,
    required this.timeAgo,
    this.vehicleNumber = 'MH-12-GV-1962',
    this.vetCertificateVerified = true,
    this.notes = '',
  });

  final String id;
  final String certificateId;
  final GoshalaTransferDirection direction;
  final String partnerName;
  final String partnerLocation;
  final String partnerPhone;
  final List<GoshalaTransferAnimalEntry> animals;
  String status; // 'Pending', 'In Transit', 'Accepted', 'Completed', 'Rejected'
  String dateLabel;
  final String timeAgo;
  final String vehicleNumber;
  final bool vetCertificateVerified;
  final String notes;

  int get animalCount => animals.length;

  bool get isOutgoing => direction == GoshalaTransferDirection.outgoing;
  bool get isIncoming => direction == GoshalaTransferDirection.incoming;

  bool get isOngoingActive =>
      isOutgoing && (status == 'Pending' || status == 'In Transit');

  bool get isIncomingActive =>
      isIncoming && (status == 'Pending' || status == 'In Transit');

  bool get isHistoryEntry =>
      status == 'Completed' || status == 'Accepted' || status == 'Rejected';

  /// Matches reference card heading ("To: Sanatan Goshala" / "From: Krishna Farm").
  String get directionTitle =>
      isOutgoing ? 'To: $partnerName' : 'From: $partnerName';

  /// Matches reference card line ("Animal: 2 (Cow, Calf)").
  String get animalCountSummary {
    if (animals.isEmpty) return 'Animal: 0';
    final speciesList = animals.map((a) => a.species).join(', ');
    return 'Animal: ${animals.length} ($speciesList)';
  }

  /// Concise list of animal names for detail display.
  String get animalNamesSummary => animals.map((a) => a.name).join(', ');

  /// Display title for synced GoshalaRequestsScreen cards.
  String get requestDisplayTitle {
    if (id == 'REQ-2044') {
      return '2 Rescued Calves — Inter-Shelter Transfer';
    }
    return '${animals.length} ${animals.length == 1 ? animals.first.species : "Animals"} ($animalNamesSummary) — Transfer';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'certificateId': certificateId,
        'direction': direction.name,
        'partnerName': partnerName,
        'partnerLocation': partnerLocation,
        'partnerPhone': partnerPhone,
        'animals': animals.map((a) => a.toJson()).toList(),
        'status': status,
        'dateLabel': dateLabel,
        'timeAgo': timeAgo,
        'vehicleNumber': vehicleNumber,
        'vetCertificateVerified': vetCertificateVerified,
        'notes': notes,
      };

  factory GoshalaTransferRecord.fromJson(Map<String, dynamic> json) {
    final rawDir = json['direction']?.toString() ?? 'outgoing';
    final rawAnimals = (json['animals'] as List<dynamic>? ?? const [])
        .map(
          (e) => GoshalaTransferAnimalEntry.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();

    return GoshalaTransferRecord(
      id: json['id']?.toString() ?? 'TRF-000',
      certificateId: json['certificateId']?.toString() ?? 'GSH-TRF-2026-000',
      direction: rawDir == 'incoming'
          ? GoshalaTransferDirection.incoming
          : GoshalaTransferDirection.outgoing,
      partnerName: json['partnerName']?.toString() ?? 'Partner Goshala',
      partnerLocation: json['partnerLocation']?.toString() ?? 'Pune',
      partnerPhone: json['partnerPhone']?.toString() ?? '+91 98000 00000',
      animals: rawAnimals,
      status: json['status']?.toString() ?? 'Pending',
      dateLabel: json['dateLabel']?.toString() ?? 'Today',
      timeAgo: json['timeAgo']?.toString() ?? 'Today',
      vehicleNumber: json['vehicleNumber']?.toString() ?? 'MH-12-GV-1962',
      vetCertificateVerified: json['vetCertificateVerified'] != false,
      notes: json['notes']?.toString() ?? '',
    );
  }
}

/// Shared Transfer repository that synchronizes Outgoing, Incoming, and History
/// transfer records with AnimalsController, Home KPIs, Requests, and Analytics.
class GoshalaTransferRepository extends ChangeNotifier {
  GoshalaTransferRepository._() {
    _seedDefaults();
    _loadFromStorage();
  }

  static final GoshalaTransferRepository instance =
      GoshalaTransferRepository._();

  static const String _storageKey = 'goshala_transfers_v1';

  final List<GoshalaTransferRecord> _records = [];
  int _sessionIncomingAnimalsAdded = 0;
  int _sessionOutgoingAnimalsRemoved = 0;

  List<GoshalaTransferRecord> get allRecords => List.unmodifiable(_records);

  /// Active ongoing outgoing transfer activities currently handled at Goshala.
  List<GoshalaTransferRecord> get outgoingRecords =>
      _records.where((r) => r.isOngoingActive).toList();

  /// Active incoming transfer records awaiting acceptance/intake.
  List<GoshalaTransferRecord> get incomingRecords =>
      _records.where((r) => r.isIncomingActive).toList();

  /// All incoming records (pending + accepted/rejected) for Requests screen sync.
  List<GoshalaTransferRecord> get allIncomingForRequests =>
      _records.where((r) => r.isIncoming).toList();

  /// Complete transfer history (all completed, accepted, and rejected transfers).
  List<GoshalaTransferRecord> get historyRecords =>
      _records.where((r) => r.isHistoryEntry).toList();

  int get ongoingCount => outgoingRecords.length;
  int get pendingIncomingCount => incomingRecords.length;

  /// Number of animals received via accepted incoming transfers in this session
  /// (used to dynamically update New Intake KPI on Home & Reports).
  int get completedIncomingAnimalCount => _sessionIncomingAnimalsAdded;

  /// Number of animals transferred out via completed outgoing transfers.
  int get completedOutgoingAnimalCount => _sessionOutgoingAnimalsRemoved;

  /// Total historical animals received across all accepted incoming records.
  int get totalHistoricalIncomingAnimals => _records
      .where((r) => r.isIncoming && (r.status == 'Accepted' || r.status == 'Completed'))
      .fold(0, (sum, r) => sum + r.animalCount);

  /// Total historical animals sent out across all completed outgoing records.
  int get totalHistoricalOutgoingAnimals => _records
      .where((r) => r.isOutgoing && r.status == 'Completed')
      .fold(0, (sum, r) => sum + r.animalCount);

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

  void _seedDefaults() {
    // Removed hardcoded fake transfers; transfers must come from backend APIs.
    _sessionIncomingAnimalsAdded = 0;
    _sessionOutgoingAnimalsRemoved = 0;
    _records.clear();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _records
          ..clear()
          ..addAll(
            decoded.map(
              (e) => GoshalaTransferRecord.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
        notifyListeners();
      }
    } catch (_) {
      // Keep default seeded records
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_records.map((r) => r.toJson()).toList()),
      );
    } catch (_) {
      // Non-fatal persistence failure
    }
  }

  /// Initiates a new Outgoing transfer for selected shelter animals.
  Future<GoshalaTransferRecord> initiateOutgoingTransfer({
    required String destinationName,
    required String destinationLocation,
    required String destinationPhone,
    required List<Animal> selectedAnimals,
    required String vehicleNumber,
    required String notes,
    required AnimalsController animalsController,
  }) async {
    final numSuffix = DateTime.now().millisecondsSinceEpoch % 1000;
    final rec = GoshalaTransferRecord(
      id: 'TRF-$numSuffix',
      certificateId: 'GSH-TRF-${DateTime.now().year}-$numSuffix',
      direction: GoshalaTransferDirection.outgoing,
      partnerName: destinationName.trim(),
      partnerLocation: destinationLocation.trim().isEmpty
          ? 'Pune District'
          : destinationLocation.trim(),
      partnerPhone: destinationPhone.trim().isEmpty
          ? '+91 98000 00000'
          : destinationPhone.trim(),
      animals: selectedAnimals
          .map(GoshalaTransferAnimalEntry.fromAnimal)
          .toList(),
      status: 'Pending',
      dateLabel: formatTodayDate(),
      timeAgo: 'Just now',
      vehicleNumber: vehicleNumber.trim().isEmpty
          ? 'MH-12-GV-1962'
          : vehicleNumber.trim(),
      notes: notes.trim().isEmpty
          ? 'Outgoing inter-shelter transfer initiated with vet fitness verification.'
          : notes.trim(),
    );

    for (final a in selectedAnimals) {
      animalsController.addActivity(
        a.id,
        AnimalActivity(
          title: 'Outgoing Transfer Scheduled -> ${rec.partnerName} (${rec.id})',
          date: formatTodayDate(),
          status: 'Transfer Pending',
          type: ActivityType.health,
        ),
      );
    }

    _records.insert(0, rec);
    await _persist();
    notifyListeners();
    await GoshalaNotificationService.instance.notifyTransferRequest(
      isIncoming: false,
      partnerName: rec.partnerName,
      animalCount: rec.animalCount,
      summary: rec.animalNamesSummary,
      transferId: rec.id,
    );
    return rec;
  }

  /// Registers a new incoming inter-shelter transfer request and notifies the Goshala owner.
  Future<GoshalaTransferRecord> receiveIncomingTransferRequest({
    required String sourcePartnerName,
    required String sourceLocation,
    required String sourcePhone,
    required List<GoshalaTransferAnimalEntry> animals,
    String vehicleNumber = 'MH-12-GV-1962',
    String notes = '',
  }) async {
    final numSuffix = DateTime.now().millisecondsSinceEpoch % 1000;
    final rec = GoshalaTransferRecord(
      id: 'TRF-IN-$numSuffix',
      certificateId: 'GSH-TRF-${DateTime.now().year}-$numSuffix',
      direction: GoshalaTransferDirection.incoming,
      partnerName: sourcePartnerName.trim(),
      partnerLocation: sourceLocation.trim(),
      partnerPhone: sourcePhone.trim(),
      animals: animals,
      status: 'Pending',
      dateLabel: formatTodayDate(),
      timeAgo: 'Just now',
      vehicleNumber: vehicleNumber,
      notes: notes,
    );
    _records.insert(0, rec);
    await _persist();
    notifyListeners();
    await GoshalaNotificationService.instance.notifyTransferRequest(
      isIncoming: true,
      partnerName: rec.partnerName,
      animalCount: rec.animalCount,
      summary: rec.animalNamesSummary,
      transferId: rec.id,
    );
    return rec;
  }

  /// Marks an active Outgoing transfer as In Transit.
  Future<void> markOutgoingInTransit(GoshalaTransferRecord record) async {
    final idx = _records.indexWhere((r) => r.id == record.id);
    if (idx == -1) return;
    _records[idx].status = 'In Transit';
    await _persist();
    notifyListeners();
  }

  /// Completes an Outgoing transfer:
  /// 1. Marks transfer Completed & moves it to History.
  /// 2. Deducts transferred-out animals from [animalsController] so Total Animals,
  ///    My Animals, Daily Care, Shelter Capacity, and Reports all update live!
  Future<int> completeOutgoingTransfer(
    GoshalaTransferRecord record,
    AnimalsController animalsController,
  ) async {
    final idx = _records.indexWhere((r) => r.id == record.id);
    if (idx == -1) return 0;

    _records[idx].status = 'Completed';
    _records[idx].dateLabel = formatTodayDate();

    int removedCount = 0;
    for (final entry in _records[idx].animals) {
      final exists = animalsController.findById(entry.id) != null;
      if (exists) {
        animalsController.remove(entry.id);
        removedCount++;
      } else {
        // Fallback match by case-insensitive name if seed IDs differed
        final byName = animalsController.animals.where(
          (a) => a.name.toLowerCase() == entry.name.toLowerCase(),
        );
        if (byName.isNotEmpty) {
          animalsController.remove(byName.first.id);
          removedCount++;
        }
      }
    }

    _sessionOutgoingAnimalsRemoved +=
        removedCount > 0 ? removedCount : _records[idx].animalCount;
    await _persist();
    notifyListeners();
    return removedCount;
  }

  /// Accepts an Incoming transfer:
  /// 1. Marks transfer Accepted & moves it to History.
  /// 2. Adds every transferred-in animal to [animalsController] so Total Animals,
  ///    New Intake, My Animals, Daily Care, Shelter Capacity, and Reports all update live!
  Future<int> acceptIncomingTransfer(
    GoshalaTransferRecord record,
    AnimalsController animalsController,
  ) async {
    final idx = _records.indexWhere((r) => r.id == record.id);
    if (idx == -1) return 0;

    final target = _records[idx];
    target.status = 'Accepted';
    target.dateLabel = formatTodayDate();

    int addedCount = 0;
    for (final entry in target.animals) {
      final alreadyPresent = animalsController.findById(entry.id) != null;
      if (!alreadyPresent) {
        animalsController.add(
          Animal(
            id: entry.id,
            name: entry.name,
            species: entry.species,
            breed: entry.breed,
            age: entry.age,
            gender: entry.gender,
            status: entry.status,
            photoUrl: entry.photoUrl ??
                (entry.species.toLowerCase().contains('calf')
                    ? 'assets/images/onboarding_healthier_animals.png'
                    : 'assets/images/onboarding_better_care.png'),
            notes:
                'Incoming transfer from ${target.partnerName} (${target.certificateId}). ${target.notes}',
            activities: [
              AnimalActivity(
                title:
                    'Incoming Transfer Accepted from ${target.partnerName} (${target.certificateId})',
                date: formatTodayDate(),
                status: entry.status,
                type: ActivityType.health,
              ),
            ],
          ),
        );
        addedCount++;
      }
    }

    _sessionIncomingAnimalsAdded +=
        addedCount > 0 ? addedCount : target.animalCount;
    await _persist();
    notifyListeners();
    return addedCount;
  }

  /// Rejects / cancels a transfer and records it in History for audit.
  Future<void> rejectTransfer(GoshalaTransferRecord record) async {
    final idx = _records.indexWhere((r) => r.id == record.id);
    if (idx == -1) return;
    _records[idx].status = 'Rejected';
    _records[idx].dateLabel = formatTodayDate();
    await _persist();
    notifyListeners();
  }

  @visibleForTesting
  void resetForTesting() {
    _seedDefaults();
    notifyListeners();
  }
}
