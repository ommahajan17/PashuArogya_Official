import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'animal.dart';

class OwnershipTransferRecord {
  final String transferId;
  final String animalId;
  final String animalName;
  final String fromFarmerName;
  final String toFarmerId;
  final String toFarmerName;
  final double salePrice;
  final String date;
  final String healthPassportCode;
  final String? notes;

  const OwnershipTransferRecord({
    required this.transferId,
    required this.animalId,
    required this.animalName,
    required this.fromFarmerName,
    required this.toFarmerId,
    required this.toFarmerName,
    required this.salePrice,
    required this.date,
    required this.healthPassportCode,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'transferId': transferId,
    'animalId': animalId,
    'animalName': animalName,
    'fromFarmerName': fromFarmerName,
    'toFarmerId': toFarmerId,
    'toFarmerName': toFarmerName,
    'salePrice': salePrice,
    'date': date,
    'healthPassportCode': healthPassportCode,
    'notes': notes,
  };

  factory OwnershipTransferRecord.fromMap(Map<String, dynamic> map) => OwnershipTransferRecord(
    transferId: map['transferId'] ?? '',
    animalId: map['animalId'] ?? '',
    animalName: map['animalName'] ?? '',
    fromFarmerName: map['fromFarmerName'] ?? '',
    toFarmerId: map['toFarmerId'] ?? '',
    toFarmerName: map['toFarmerName'] ?? '',
    salePrice: (map['salePrice'] as num?)?.toDouble() ?? 0.0,
    date: map['date'] ?? '',
    healthPassportCode: map['healthPassportCode'] ?? '',
    notes: map['notes'],
  );
}

class BuyerFarmer {
  final String id; // Unique Farmer ID e.g. FAR-MH-4420
  final String name;
  final String phone;
  final String village;
  final String district;
  final String state;
  final String farmName;
  final int farmCapacity;
  final List<Animal> animals;
  final bool isVerified;
  final String registeredDate;
  final double rating;

  BuyerFarmer({
    required this.id,
    required this.name,
    required this.phone,
    required this.village,
    required this.district,
    this.state = 'Maharashtra',
    required this.farmName,
    required this.farmCapacity,
    List<Animal>? animals,
    this.isVerified = true,
    this.registeredDate = '12 Jan 2024',
    this.rating = 4.9,
  }) : animals = animals ?? [];

  int get cowCount => animals.length;
  int get availableSlots => (farmCapacity - animals.length).clamp(0, 99);

  BuyerFarmer copyWith({
    String? id,
    String? name,
    String? phone,
    String? village,
    String? district,
    String? state,
    String? farmName,
    int? farmCapacity,
    List<Animal>? animals,
    bool? isVerified,
    String? registeredDate,
    double? rating,
  }) => BuyerFarmer(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    village: village ?? this.village,
    district: district ?? this.district,
    state: state ?? this.state,
    farmName: farmName ?? this.farmName,
    farmCapacity: farmCapacity ?? this.farmCapacity,
    animals: animals ?? List.from(this.animals),
    isVerified: isVerified ?? this.isVerified,
    registeredDate: registeredDate ?? this.registeredDate,
    rating: rating ?? this.rating,
  );
}

class FarmerRegistryService extends ChangeNotifier {
  static final FarmerRegistryService _instance = FarmerRegistryService._internal();
  factory FarmerRegistryService() => _instance;

  FarmerRegistryService._internal() {
    _initDefaultFarmers();
    _loadTransfers();
  }

  static const _transfersKey = 'pashuarogya_transfers_history';

  final List<OwnershipTransferRecord> _transfers = [];
  List<OwnershipTransferRecord> get transfers => List.unmodifiable(_transfers);

  List<BuyerFarmer> _farmers = [];
  List<BuyerFarmer> get farmers => List.unmodifiable(_farmers);

  void resetForTesting() {
    _initDefaultFarmers();
    _transfers.clear();
    notifyListeners();
  }

  void _initDefaultFarmers() {
    _farmers = [
      BuyerFarmer(
        id: 'FAR-MH-4420',
        name: 'Ramesh Patil',
        phone: '+91 98230 19823',
        village: 'Baramati',
        district: 'Pune',
        farmName: 'Patil Organic Dairy & Breeding Farm',
        farmCapacity: 8,
        animals: [
          Animal(
            id: 'PA-BUYER-01',
            name: 'Kapila',
            species: 'Cow',
            breed: 'Gir Cow',
            age: '4 years',
            dailyMilk: 12.0,
            status: 'Healthy',
            tagNumber: 'MH-12-88201',
          ),
          Animal(
            id: 'PA-BUYER-02',
            name: 'Radhika',
            species: 'Cow',
            breed: 'Sahiwal Cow',
            age: '3 years',
            dailyMilk: 9.5,
            status: 'Healthy',
            tagNumber: 'MH-12-88202',
          ),
          Animal(
            id: 'PA-BUYER-03',
            name: 'Bheema',
            species: 'Buffalo',
            breed: 'Murrah Buffalo',
            age: '5 years',
            dailyMilk: 11.0,
            status: 'Healthy',
            tagNumber: 'MH-12-88203',
          ),
          Animal(
            id: 'PA-BUYER-04',
            name: 'Sundari',
            species: 'Cow',
            breed: 'HF Cross',
            age: '2.5 years',
            dailyMilk: 14.0,
            status: 'Healthy',
            tagNumber: 'MH-12-88204',
          ),
        ],
      ),
      BuyerFarmer(
        id: 'FAR-MH-7712',
        name: 'Dnyaneshwar Shinde',
        phone: '+91 98901 88214',
        village: 'Shirur',
        district: 'Pune',
        farmName: 'Shinde Agro Dairy Farm',
        farmCapacity: 6,
        animals: [
          Animal(
            id: 'PA-BUYER-05',
            name: 'Mogra',
            species: 'Cow',
            breed: 'Red Sindhi',
            age: '3.5 years',
            dailyMilk: 8.5,
            status: 'Healthy',
            tagNumber: 'MH-12-77101',
          ),
          Animal(
            id: 'PA-BUYER-06',
            name: 'Laxmi Gau',
            species: 'Cow',
            breed: 'Gir Cow',
            age: '4 years',
            dailyMilk: 10.5,
            status: 'Healthy',
            tagNumber: 'MH-12-77102',
          ),
        ],
      ),
      BuyerFarmer(
        id: 'FAR-MH-8831',
        name: 'Santosh Jadhav',
        phone: '+91 97654 32109',
        village: 'Indapur',
        district: 'Pune',
        farmName: 'Jadhav Cattle Breeding Centre',
        farmCapacity: 10,
        animals: [
          Animal(
            id: 'PA-BUYER-07',
            name: 'Surabhi',
            species: 'Cow',
            breed: 'Rathi Cow',
            age: '3 years',
            dailyMilk: 9.0,
            status: 'Healthy',
            tagNumber: 'MH-12-88301',
          ),
          Animal(
            id: 'PA-BUYER-08',
            name: 'Kaveri',
            species: 'Cow',
            breed: 'Gir Cow',
            age: '5 years',
            dailyMilk: 13.0,
            status: 'Healthy',
            tagNumber: 'MH-12-88302',
          ),
          Animal(
            id: 'PA-BUYER-09',
            name: 'Arjuna',
            species: 'Buffalo',
            breed: 'Jaffrabadi',
            age: '6 years',
            dailyMilk: 12.5,
            status: 'Healthy',
            tagNumber: 'MH-12-88303',
          ),
        ],
      ),
      BuyerFarmer(
        id: 'FAR-MH-9944',
        name: 'Vikas Gaikwad',
        phone: '+91 94231 66789',
        village: 'Khed',
        district: 'Pune',
        farmName: 'Gaikwad Family Dairy Farm',
        farmCapacity: 5,
        animals: [
          Animal(
            id: 'PA-BUYER-10',
            name: 'Manik',
            species: 'Cow',
            breed: 'Khillari',
            age: '4 years',
            dailyMilk: 7.0,
            status: 'Healthy',
            tagNumber: 'MH-12-99401',
          ),
        ],
      ),
    ];
  }

  /// Searches for farmer by unique ID (e.g. FAR-MH-4420), phone number, or name
  BuyerFarmer? findFarmerById(String query) {
    final clean = query.trim().toUpperCase();
    if (clean.isEmpty) return null;

    for (final f in _farmers) {
      if (f.id.toUpperCase() == clean ||
          f.phone.replaceAll(RegExp(r'\D'), '').endsWith(clean.replaceAll(RegExp(r'\D'), '')) && clean.length >= 6 ||
          f.name.toUpperCase().contains(clean)) {
        return f;
      }
    }

    // If a user types a new valid unique ID like FAR-MH-XXXX, dynamically register them
    if (clean.startsWith('FAR-') || clean.startsWith('PA-FAR-') || (clean.length >= 6 && RegExp(r'^\d+$').hasMatch(clean))) {
      final generatedId = clean.startsWith('FAR-') ? clean : 'FAR-MH-${clean.replaceAll(RegExp(r'\D'), '').padLeft(4, '0')}';
      final dynamicFarmer = BuyerFarmer(
        id: generatedId,
        name: 'Verified Farmer ($generatedId)',
        phone: '+91 98220 54321',
        village: 'Haveli',
        district: 'Pune',
        farmName: '$generatedId Dairy & Cattle Farm',
        farmCapacity: 6,
        animals: [
          Animal(
            id: 'PA-BUYER-DYN-01',
            name: 'Chandani',
            species: 'Cow',
            breed: 'Gir Cow',
            age: '3 years',
            dailyMilk: 10.0,
            status: 'Healthy',
          ),
          Animal(
            id: 'PA-BUYER-DYN-02',
            name: 'Kalyani',
            species: 'Cow',
            breed: 'Sahiwal',
            age: '4 years',
            dailyMilk: 9.0,
            status: 'Healthy',
          ),
        ],
      );
      _farmers.add(dynamicFarmer);
      notifyListeners();
      return dynamicFarmer;
    }

    return null;
  }

  /// Transfers ownership of the animal to buyer farmer
  OwnershipTransferRecord transferAnimal({
    required Animal animal,
    required String toFarmerId,
    required String fromFarmerName,
    double salePrice = 0.0,
    String? notes,
  }) {
    final buyer = findFarmerById(toFarmerId);
    if (buyer == null) {
      throw Exception('Buyer farmer with ID "$toFarmerId" not found in PashuArogya registry.');
    }

    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final transferId = 'TRX-${now.year}-${now.millisecondsSinceEpoch % 100000}';

    // 1. Add transfer activity to the animal's records
    final transferActivity = AnimalActivity(
      title: 'Ownership Transferred to ${buyer.name} (${buyer.id})',
      date: dateStr,
      status: 'Ownership Transferred',
      type: ActivityType.health,
    );

    final handoverVetRecord = VetHealthRecord(
      id: 'VR-TRANSFER-${now.millisecondsSinceEpoch}',
      doctorName: 'Digital Handoff Protocol (PashuArogya)',
      clinicOrHospital: 'PashuArogya Official Registry',
      date: dateStr,
      diagnosis: 'Ownership & Digital Health Passport Transfer',
      symptoms: 'Healthy handover — all longitudinal health records transferred',
      treatment: 'Permanent transfer from $fromFarmerName to ${buyer.name}',
      notes: notes ?? 'Transferred for ₹${salePrice.toStringAsFixed(0)}. Full longitudinal medical passport intact.',
      isVerifiedByVet: true,
    );

    final updatedAnimal = animal.copyWith(
      activities: [transferActivity, ...animal.activities],
      vetRecords: [handoverVetRecord, ...animal.vetRecords],
    );

    // 2. Increase the new owner's animal records (deducted from owner in controller)
    final existingIndex = buyer.animals.indexWhere((a) => a.id == animal.id);
    if (existingIndex == -1) {
      buyer.animals.insert(0, updatedAnimal);
    } else {
      buyer.animals[existingIndex] = updatedAnimal;
    }

    final record = OwnershipTransferRecord(
      transferId: transferId,
      animalId: animal.id,
      animalName: animal.name,
      fromFarmerName: fromFarmerName,
      toFarmerId: buyer.id,
      toFarmerName: buyer.name,
      salePrice: salePrice,
      date: dateStr,
      healthPassportCode: animal.healthPassportCode,
      notes: notes,
    );

    _transfers.insert(0, record);
    _persistTransfers();
    notifyListeners();
    return record;
  }

  Future<void> _loadTransfers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_transfersKey);
      if (list != null && list.isNotEmpty) {
        _transfers.clear();
        for (final item in list) {
          try {
            _transfers.add(OwnershipTransferRecord.fromMap(jsonDecode(item)));
          } catch (_) {}
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _persistTransfers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _transfers.map((t) => jsonEncode(t.toMap())).toList();
      await prefs.setStringList(_transfersKey, encoded);
    } catch (_) {}
  }
}
