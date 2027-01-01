import 'package:material_ui/material_ui.dart';

class PharmacyStore {
  const PharmacyStore({
    required this.id,
    required this.name,
    required this.distance,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.isOpen,
    required this.timings,
    required this.address,
    required this.phone,
    required this.deliveryAvailable,
    required this.deliveryRadius,
    required this.ownerName,
    required this.ownerTitle,
    required this.ownerExperience,
    required this.licenseNumber,
    required this.specialties,
    required this.availableMedicineIds,
    required this.medicinePrices,
  });

  final String id;
  final String name;
  final String distance;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final bool isOpen;
  final String timings;
  final String address;
  final String phone;
  final bool deliveryAvailable;
  final String deliveryRadius;
  final String ownerName;
  final String ownerTitle;
  final String ownerExperience;
  final String licenseNumber;
  final List<String> specialties;
  final List<String> availableMedicineIds;
  final Map<String, int> medicinePrices;

  bool hasMedicine(String medicineId) =>
      availableMedicineIds.contains(medicineId);

  bool get hasMedicinesInStock => availableMedicineIds.isNotEmpty;

  int getPrice(MedicineProduct medicine) =>
      medicinePrices[medicine.id] ?? medicine.price;
}

class MedicineProduct {
  const MedicineProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.dosage,
    required this.indication,
    required this.icon,
    required this.tag,
    this.primaryStoreName = 'Pashu Care Medical Store',
    this.stockCount = 20,
    this.manufacturer = 'Licensed Vet Pharma',
    this.activeIngredient = 'Veterinary Salt Formulation',
    this.packaging = 'Standard Pack',
    this.expiryDate = 'Exp: Dec 2027',
    this.availableStoreIds = const ['PHARM-01', 'PHARM-02', 'PHARM-03'],
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String dosage;
  final String indication;
  final IconData icon;
  final String tag;
  final String primaryStoreName;
  final int stockCount;
  final String manufacturer;
  final String activeIngredient;
  final String packaging;
  final String expiryDate;
  final List<String> availableStoreIds;
}

class MedicineOrderItem {
  const MedicineOrderItem({
    required this.medicineId,
    required this.medicineName,
    required this.quantity,
    required this.unitPrice,
  });

  final String medicineId;
  final String medicineName;
  final int quantity;
  final int unitPrice;

  int get totalPrice => unitPrice * quantity;
}

class MedicinePurchaseRecord {
  const MedicinePurchaseRecord({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.storePhone,
    required this.items,
    required this.totalAmount,
    required this.deliveryMode,
    required this.farmerName,
    required this.farmerPhone,
    required this.deliveryAddress,
    required this.date,
    required this.status,
    this.prescriptionAttached = false,
    this.paymentMethod = 'Cash on Delivery',
  });

  final String id;
  final String storeId;
  final String storeName;
  final String storePhone;
  final List<MedicineOrderItem> items;
  final int totalAmount;
  final String deliveryMode; // 'Farm Delivery' or 'Counter Pickup'
  final String farmerName;
  final String farmerPhone;
  final String deliveryAddress;
  final DateTime date;
  final String status; // 'Preparing Package', 'Out for Delivery', 'Ready for Pickup', 'Delivered'
  final bool prescriptionAttached;
  final String paymentMethod;
}

class ManureRecord {
  const ManureRecord({
    required this.id,
    required this.type, // 'buy' or 'sell'
    required this.itemTitle,
    required this.counterpartyName,
    required this.counterpartyPhone,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalAmount,
    required this.date,
    required this.status,
    required this.location,
    this.transportIncluded = true,
  });

  final String id;
  final String type; // 'buy' (खरेदी) or 'sell' (विक्री)
  final String itemTitle;
  final String counterpartyName; // Seller for buy, Buyer for sell
  final String counterpartyPhone;
  final String quantity;
  final String pricePerUnit;
  final int totalAmount;
  final DateTime date;
  final String status; // 'Booking Confirmed', 'Tractor Dispatched', 'Active Listing', 'Sold'
  final String location;
  final bool transportIncluded;
}

class PharmacyPrescriptionMatch {
  const PharmacyPrescriptionMatch({
    required this.store,
    required this.prescribedCount,
    required this.availableCount,
    required this.matchedMedicines,
    required this.missingMedicines,
    required this.totalMedicinePrice,
    required this.isFullMatch,
  });

  final PharmacyStore store;
  final int prescribedCount;
  final int availableCount;
  final List<MedicineProduct> matchedMedicines;
  final List<MedicineProduct> missingMedicines;
  final int totalMedicinePrice;
  final bool isFullMatch;
}

class MarketplaceService {
  MarketplaceService._internal() {
    _initDefaults();
  }

  static final MarketplaceService instance = MarketplaceService._internal();

  List<PharmacyStore> _stores = [];
  List<MedicineProduct> _medicines = [];
  List<MedicinePurchaseRecord> _medicinePurchases = [];
  List<ManureRecord> _manurePurchases = [];
  List<ManureRecord> _manureSales = [];

  List<PharmacyStore> get stores => List.unmodifiable(_stores);
  List<MedicineProduct> get medicines => List.unmodifiable(_medicines);
  List<MedicinePurchaseRecord> get medicinePurchases =>
      List.unmodifiable(_medicinePurchases);
  List<ManureRecord> get manurePurchases => List.unmodifiable(_manurePurchases);
  List<ManureRecord> get manureSales => List.unmodifiable(_manureSales);

  void _initDefaults() {
    _medicines = [];
    _stores = [];
    _medicinePurchases = [];
    _manurePurchases = [];
    _manureSales = [];
  }

  void addMedicinePurchase(MedicinePurchaseRecord record) {
    _medicinePurchases.insert(0, record);
  }

  void addManurePurchase(ManureRecord record) {
    _manurePurchases.insert(0, record);
  }

  void addManureSale(ManureRecord record) {
    _manureSales.insert(0, record);
  }

  /// Smart Prescription Matching Algorithm:
  /// 1. Finds medical stores having all (or matching) prescribed medicines.
  /// 2. Prioritizes stores with 100% medicines in stock FIRST!
  /// 3. Secondary sort by Nearest Distance (distanceKm asc) and Lowest Price (totalMedicinePrice asc).
  List<PharmacyPrescriptionMatch> matchPrescription(
    List<String> prescribedMedicineIds,
  ) {
    final results = <PharmacyPrescriptionMatch>[];

    for (final store in _stores) {
      final matched = <MedicineProduct>[];
      final missing = <MedicineProduct>[];
      int totalPrice = 0;

      for (final medId in prescribedMedicineIds) {
        final med = _medicines.firstWhere(
          (m) => m.id == medId,
          orElse: () => _medicines.first,
        );
        if (store.hasMedicine(medId)) {
          matched.add(med);
          totalPrice += store.getPrice(med);
        } else {
          missing.add(med);
        }
      }

      final isFullMatch = missing.isEmpty && matched.length == prescribedMedicineIds.length;

      results.add(
        PharmacyPrescriptionMatch(
          store: store,
          prescribedCount: prescribedMedicineIds.length,
          availableCount: matched.length,
          matchedMedicines: matched,
          missingMedicines: missing,
          totalMedicinePrice: totalPrice,
          isFullMatch: isFullMatch,
        ),
      );
    }

    // Sort order:
    // 1. Full matches first (all medicines available)
    // 2. Nearest distance
    // 3. Lowest price
    results.sort((a, b) {
      if (a.isFullMatch != b.isFullMatch) {
        return a.isFullMatch ? -1 : 1;
      }
      if (a.availableCount != b.availableCount) {
        return b.availableCount.compareTo(a.availableCount);
      }
      final distCmp = a.store.distanceKm.compareTo(b.store.distanceKm);
      if (distCmp != 0) return distCmp;
      return a.totalMedicinePrice.compareTo(b.totalMedicinePrice);
    });

    return results;
  }

  void resetForTesting() {
    _initDefaults();
  }
}
