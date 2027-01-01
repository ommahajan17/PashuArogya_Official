import 'package:material_ui/material_ui.dart';

import '../../Services/backend_goshala_repository.dart';

enum GoshalaStoreMode { food, medicines }

/// Product item exclusively for Goshala Animal Food or Veterinary Medicines.
class GoshalaSupplyProduct {
  const GoshalaSupplyProduct({
    required this.id,
    required this.mode,
    required this.name,
    required this.brand,
    required this.category,
    required this.packSize,
    required this.description,
    required this.highlights,
    required this.specs,
    required this.suitableFor,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviewCount,
    required this.deliveryEta,
    required this.sellerName,
    required this.imageUrl,
    required this.fallbackAsset,
    required this.accentColor,
    required this.icon,
    required this.restockDelta,
    this.requiresVetRx = false,
  });

  final String id;
  final GoshalaStoreMode mode;
  final String name;
  final String brand;
  final String category;
  final String packSize;
  final String description;
  final List<String> highlights;
  final Map<String, String> specs;
  final String suitableFor;
  final int price;
  final int mrp;
  final double rating;
  final int reviewCount;
  final String deliveryEta;
  final String sellerName;
  final String imageUrl;
  final String fallbackAsset;
  final Color accentColor;
  final IconData icon;
  final int restockDelta; // kg for food, units for medicine
  final bool requiresVetRx;

  int get discountPercent =>
      mrp <= 0 ? 0 : (((mrp - price) / mrp) * 100).round().clamp(0, 90);

  String get restockUnitLabel =>
      mode == GoshalaStoreMode.food ? '+$restockDelta kg' : '+$restockDelta units';
}

class GoshalaCartItem {
  GoshalaCartItem({required this.product, this.quantity = 1});

  final GoshalaSupplyProduct product;
  int quantity;

  int get totalPrice => product.price * quantity;
  int get totalMrp => product.mrp * quantity;
  int get totalSavings => (product.mrp - product.price) * quantity;
  int get totalRestockDelta => product.restockDelta * quantity;
}

class GoshalaOrderLineSummary {
  const GoshalaOrderLineSummary({
    required this.productId,
    required this.name,
    required this.packSize,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String name;
  final String packSize;
  final int quantity;
  final int unitPrice;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'packSize': packSize,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory GoshalaOrderLineSummary.fromJson(Map<String, dynamic> json) {
    return GoshalaOrderLineSummary(
      productId: json['productId']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Item',
      packSize: json['packSize']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
    );
  }
}

class GoshalaSupplyOrder {
  const GoshalaSupplyOrder({
    required this.orderId,
    required this.mode,
    required this.items,
    required this.mrpTotal,
    required this.discount,
    required this.totalAmount,
    required this.recipientName,
    required this.deliveryAddress,
    required this.phone,
    required this.paymentMethod,
    required this.orderDateLabel,
    required this.expectedDeliveryLabel,
    required this.restockedAmount,
    required this.restockUnit,
    this.statusStep = 0,
    this.status = 'REQUESTED',
  });

  final String orderId;
  final GoshalaStoreMode mode;
  final List<GoshalaOrderLineSummary> items;
  final int mrpTotal;
  final int discount;
  final int totalAmount;
  final String recipientName;
  final String deliveryAddress;
  final String phone;
  final String paymentMethod;
  final String orderDateLabel;
  final String expectedDeliveryLabel;
  final int restockedAmount;
  final String restockUnit;
  final int statusStep; // 0=Requested, 1=Confirmed, 2=Fulfilled
  final String status;

  int get totalItemsCount =>
      items.fold<int>(0, (sum, line) => sum + line.quantity);

  factory GoshalaSupplyOrder.fromBackend(Map<String, Object?> row) {
    final rawMode = row['mode']?.toString().toUpperCase();
    final mode =
        rawMode == 'MEDICINES' ? GoshalaStoreMode.medicines : GoshalaStoreMode.food;
    final rawStatus = (row['status']?.toString() ?? 'REQUESTED').toUpperCase();
    final rawItems = row['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map(
          (item) => GoshalaOrderLineSummary(
            productId: item['productId']?.toString() ?? '',
            name: item['name']?.toString() ?? 'Item',
            packSize: item['packSize']?.toString() ?? '',
            quantity: (item['quantity'] as num?)?.toInt() ?? 1,
            unitPrice: 0,
          ),
        )
        .toList(growable: false);
    final createdAt = (row['created_at'] ?? row['createdAt'])?.toString() ?? '';
    final dateLabel = createdAt.length >= 10 ? createdAt.substring(0, 10) : 'Recent';
    final statusStep = switch (rawStatus) {
      'CONFIRMED' => 1,
      'FULFILLED' => 2,
      'CANCELLED' => -1,
      _ => 0,
    };

    return GoshalaSupplyOrder(
      orderId: row['id']?.toString() ?? '',
      mode: mode,
      items: items,
      mrpTotal: 0,
      discount: 0,
      totalAmount: 0,
      recipientName:
          (row['recipient_name'] ?? row['recipientName'])?.toString() ?? 'Goshala',
      deliveryAddress:
          (row['delivery_address'] ?? row['deliveryAddress'])?.toString() ?? '',
      phone: row['phone']?.toString() ?? '',
      paymentMethod: 'No payment captured in-app',
      orderDateLabel: dateLabel,
      expectedDeliveryLabel: 'Awaiting supplier confirmation',
      restockedAmount: 0,
      restockUnit: mode == GoshalaStoreMode.food ? 'kg' : 'units',
      statusStep: statusStep,
      status: rawStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'mode': mode.name,
        'items': items.map((e) => e.toJson()).toList(),
        'mrpTotal': mrpTotal,
        'discount': discount,
        'totalAmount': totalAmount,
        'recipientName': recipientName,
        'deliveryAddress': deliveryAddress,
        'phone': phone,
        'paymentMethod': paymentMethod,
        'orderDateLabel': orderDateLabel,
        'expectedDeliveryLabel': expectedDeliveryLabel,
        'restockedAmount': restockedAmount,
        'restockUnit': restockUnit,
        'statusStep': statusStep,
        'status': status,
      };

  factory GoshalaSupplyOrder.fromJson(Map<String, dynamic> json) {
    return GoshalaSupplyOrder(
      orderId: json['orderId']?.toString() ?? '',
      mode: json['mode']?.toString() == 'medicines'
          ? GoshalaStoreMode.medicines
          : GoshalaStoreMode.food,
      items: (json['items'] as List<dynamic>? ?? const [])
          .map(
            (e) => GoshalaOrderLineSummary.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      mrpTotal: (json['mrpTotal'] as num?)?.toInt() ?? 0,
      discount: (json['discount'] as num?)?.toInt() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      recipientName: json['recipientName']?.toString() ?? 'Goshala',
      deliveryAddress: json['deliveryAddress']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? 'No payment captured in-app',
      orderDateLabel: json['orderDateLabel']?.toString() ?? 'Recent',
      expectedDeliveryLabel:
          json['expectedDeliveryLabel']?.toString() ?? 'Awaiting supplier confirmation',
      restockedAmount: (json['restockedAmount'] as num?)?.toInt() ?? 0,
      restockUnit: json['restockUnit']?.toString() ?? 'kg',
      statusStep: (json['statusStep'] as num?)?.toInt() ?? 0,
      status: (json['status']?.toString() ?? 'REQUESTED').toUpperCase(),
    );
  }
}

/// Flipkart-style Goshala Store repository managing exclusive Animal Food &
/// Veterinary Medicine catalogs, mode-scoped Carts, Order History, and live
/// Shelter Capacity auto-restock synchronization.
class GoshalaStoreRepository extends ChangeNotifier {
  GoshalaStoreRepository._();

  static final GoshalaStoreRepository instance = GoshalaStoreRepository._();

  // Exclusive Animal Food & Fodder Catalog (NO manure, NO medicines)
  static const List<GoshalaSupplyProduct> foodCatalog = [
    GoshalaSupplyProduct(
      id: 'FOOD-001',
      mode: GoshalaStoreMode.food,
      name: 'Fresh Green Maize & Super Napier Fodder',
      brand: 'Kisan Fodder Bank',
      category: 'Green Fodder',
      packSize: '100 kg Fresh Bundle',
      description:
          'Farm-fresh chaff-ready green maize and CO-4 Super Napier fodder harvested at milk stage for maximum palatability, digestibility, and daily cattle energy.',
      highlights: [
        'Harvested fresh daily — rich in digestible green energy',
        'Ideal for cows, buffaloes, and growing shelter calves',
        'Pesticide-free natural farm fodder delivered in bundles',
      ],
      specs: {
        'Pack Weight': '100 kg Bundle',
        'Crude Protein': '10.5% – 12%',
        'Moisture': 'Fresh Green (70%)',
        'Shelf Life': '2–3 Days (Cool Shade)',
      },
      suitableFor: 'Cows, Buffaloes & Calves',
      price: 650,
      mrp: 820,
      rating: 4.9,
      reviewCount: 218,
      deliveryEta: 'Free Delivery • Tomorrow, 8 AM',
      sellerName: 'Sahyadri Fodder Co-op, Pune',
      imageUrl:
          'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_better_care.png',
      accentColor: Color(0xFF15803D),
      icon: Icons.grass_rounded,
      restockDelta: 100,
    ),
    GoshalaSupplyProduct(
      id: 'FOOD-002',
      mode: GoshalaStoreMode.food,
      name: 'Sun-Cured Sorghum Kadba (Dry Hay Bales)',
      brand: 'Deccan Agro Roughage',
      category: 'Dry Hay',
      packSize: '100 kg Compressed Bales',
      description:
          'Clean, dust-free sun-cured Jowar Kadba dry hay bales providing essential long-stem dietary fiber for healthy rumen function throughout the year.',
      highlights: [
        'Low moisture (<12%) — zero fungal spoilage in storage',
        'Easy-to-stack compressed shelter bales for fodder rooms',
        'Essential roughage fiber for healthy cattle digestion',
      ],
      specs: {
        'Pack Weight': '100 kg (4 x 25 kg Bales)',
        'Dietary Fiber': '34% Crude Fiber',
        'Storage Life': '6+ Months Dry Storage',
        'Origin': 'Baramati, Maharashtra',
      },
      suitableFor: 'All Adult Cattle & Buffaloes',
      price: 1150,
      mrp: 1400,
      rating: 4.8,
      reviewCount: 164,
      deliveryEta: 'Free Delivery • Tomorrow, 11 AM',
      sellerName: 'Deccan Agro Roughage Depot',
      imageUrl:
          'https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_preventive_care.png',
      accentColor: Color(0xFFB45309),
      icon: Icons.inventory_2_outlined,
      restockDelta: 100,
    ),
    GoshalaSupplyProduct(
      id: 'FOOD-003',
      mode: GoshalaStoreMode.food,
      name: 'Balanced Cattle Pellet Feed (BIS Type-1)',
      brand: 'PashuPoshan Nutrition',
      category: 'Concentrates',
      packSize: '50 kg Moisture-Lock Bag',
      description:
          'Scientifically formulated high-protein cattle feed pellets fortified with bypass fat, chelated minerals, probiotics, and vitamins A, D3 & E for shelter recovery and vitality.',
      highlights: [
        '20% Crude Protein & 4% Fat — BIS Type-1 certified',
        'Fortified with live yeast probiotics for gut immunity',
        'Improves body condition score in rescued weak cattle',
      ],
      specs: {
        'Pack Weight': '50 kg Sealed Bag',
        'Crude Protein': '20% Min',
        'TDN Energy': '72%',
        'Dosage': '1.5 – 2.5 kg / animal / day',
      },
      suitableFor: 'Cows, Buffaloes & Recovering Cattle',
      price: 1380,
      mrp: 1650,
      rating: 4.9,
      reviewCount: 342,
      deliveryEta: 'Free Delivery • Tomorrow, 2 PM',
      sellerName: 'PashuPoshan Certified Mill',
      imageUrl:
          'https://images.unsplash.com/photo-1516467508483-a7212febe31a?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_healthier_animals.png',
      accentColor: Color(0xFF047857),
      icon: Icons.grain_rounded,
      restockDelta: 50,
    ),
    GoshalaSupplyProduct(
      id: 'FOOD-004',
      mode: GoshalaStoreMode.food,
      name: 'Chelated Mineral Mixture & Salt Lick Block',
      brand: 'GauShakti NutriCare',
      category: 'Supplements',
      packSize: '10 kg Bucket + 2 Lick Blocks',
      description:
          'Area-specific chelated calcium, phosphorus, zinc, copper, and cobalt supplement designed to correct mineral deficiencies and improve coat health and immunity.',
      highlights: [
        'Prevents pica, weakness, and bone mineral depletion',
        'Includes 2 Himalayan mineral lick blocks for sheds',
        'Vet-recommended daily ration top-dressing formula',
      ],
      specs: {
        'Pack Weight': '10 kg + 2x 2 kg Blocks',
        'Calcium : Phosphorus': '2 : 1 Balanced Ratio',
        'Vitamins': 'Vit A, D3, E + Biotin',
        'Dosage': '50 g / adult animal / day',
      },
      suitableFor: 'All Goshala Herd Animals',
      price: 940,
      mrp: 1150,
      rating: 4.7,
      reviewCount: 129,
      deliveryEta: 'Free Delivery • Tomorrow, 4 PM',
      sellerName: 'GauShakti Vet Nutrition',
      imageUrl:
          'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_better_care.png',
      accentColor: Color(0xFF0284C7),
      icon: Icons.spa_outlined,
      restockDelta: 25,
    ),
    GoshalaSupplyProduct(
      id: 'FOOD-005',
      mode: GoshalaStoreMode.food,
      name: 'Calf Starter & Milk Replacer Formula',
      brand: 'VatsaGrow Dairy Care',
      category: 'Supplements',
      packSize: '25 kg Bag',
      description:
          'High-digestibility calf starter crumbles and milk-replacer blend enriched with colostrum immunoglobulins for orphaned and rescued young calves.',
      highlights: [
        '22% highly digestible protein for rapid calf growth',
        'Prevents calf scour and boosts early rumen development',
        'Easy-mix warm water formulation for orphaned calves',
      ],
      specs: {
        'Pack Weight': '25 kg Bag',
        'Crude Protein': '22% Min',
        'Age Group': '2 Weeks – 6 Months',
        'Key Nutrients': 'Lysine, Vit B-Complex, Prebiotics',
      },
      suitableFor: 'Rescued & Growing Calves',
      price: 1890,
      mrp: 2200,
      rating: 4.8,
      reviewCount: 95,
      deliveryEta: 'Free Delivery • Tomorrow, 5 PM',
      sellerName: 'VatsaGrow Livestock Foods',
      imageUrl:
          'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_healthier_animals.png',
      accentColor: Color(0xFF7C3AED),
      icon: Icons.child_care_rounded,
      restockDelta: 25,
    ),
    GoshalaSupplyProduct(
      id: 'FOOD-006',
      mode: GoshalaStoreMode.food,
      name: 'Natural Cottonseed Cake (Saraki Pend)',
      brand: 'Vidarbha Oil Millers',
      category: 'Concentrates',
      packSize: '50 kg Gunny Sack',
      description:
          'Cold-pressed natural cottonseed oilcake rich in slow-release energy and natural fiber — traditional trusted feed for Gir, Sahiwal cows, and Murrah buffaloes.',
      highlights: [
        '100% pure cold-pressed cake — no synthetic fillers',
        'Boosts stamina and healthy weight recovery',
        'Soaks easily overnight for morning feed ration',
      ],
      specs: {
        'Pack Weight': '50 kg Sack',
        'Crude Protein': '23% Natural',
        'Oil Content': '7% Cold-Pressed',
        'Origin': 'Akola, Maharashtra',
      },
      suitableFor: 'Cows & Buffaloes',
      price: 1620,
      mrp: 1850,
      rating: 4.8,
      reviewCount: 188,
      deliveryEta: 'Free Delivery • In 2 Days',
      sellerName: 'Vidarbha Direct Agro Mills',
      imageUrl:
          'https://images.unsplash.com/photo-1596733430284-f7437764b1a9?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_preventive_care.png',
      accentColor: Color(0xFF0F766E),
      icon: Icons.agriculture_rounded,
      restockDelta: 50,
    ),
  ];

  // Exclusive Veterinary Animal Medicines Catalog (NO food, NO manure)
  static const List<GoshalaSupplyProduct> medicineCatalog = [
    GoshalaSupplyProduct(
      id: 'MED-001',
      mode: GoshalaStoreMode.medicines,
      name: 'Oxytetracycline LA Vet Injection (200 mg/ml)',
      brand: 'VetShield Pharma',
      category: 'Antibiotics',
      packSize: '100 ml Sterile Vial',
      description:
          'Long-acting broad-spectrum veterinary antibiotic indicated for respiratory tract infections, Lumpy Skin secondary bacterial lesions, foot rot, and acute mastitis in cattle.',
      highlights: [
        'Sustained 72-hour therapeutic action per IM dose',
        'Essential Goshala isolation-ward antimicrobial stock',
        'Sealed cold-verified veterinary batch with long expiry',
      ],
      specs: {
        'Composition': 'Oxytetracycline Dihydrate 200 mg/ml',
        'Pack Size': '100 ml Multi-Dose Vial',
        'Route': 'Deep Intramuscular (Vet Supervised)',
        'Storage': 'Below 25°C, Protected from Light',
      },
      suitableFor: 'Cattle, Buffaloes, Calves & Goats',
      price: 245,
      mrp: 310,
      rating: 4.9,
      reviewCount: 184,
      deliveryEta: 'Express Vet Delivery • Today, 7 PM',
      sellerName: 'Khed Authorized Vet Pharmacy',
      imageUrl:
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_preventive_care.png',
      accentColor: Color(0xFF0284C7),
      icon: Icons.vaccines_rounded,
      restockDelta: 20,
      requiresVetRx: true,
    ),
    GoshalaSupplyProduct(
      id: 'MED-002',
      mode: GoshalaStoreMode.medicines,
      name: 'Meloxicam + Paracetamol Vet Bolus',
      brand: 'PashuRelief Labs',
      category: 'Pain & Fever',
      packSize: 'Box of 10 Strips (40 Boluses)',
      description:
          'Fast-acting veterinary anti-inflammatory, analgesic, and antipyretic bolus for high fever, lameness, joint swelling, post-accident trauma, and musculoskeletal pain.',
      highlights: [
        'Rapid fever reduction & safe gastric profile for cattle',
        'Easy oral bolus administration for shelter staff',
        'Essential first-line fever & hoof-pain care pack',
      ],
      specs: {
        'Composition': 'Meloxicam 100 mg + Paracetamol 1500 mg',
        'Pack Size': '40 Boluses (10 x 4 Strips)',
        'Indication': 'Fever, Lameness, Swelling, Pain',
        'Shelf Life': '24 Months',
      },
      suitableFor: 'Cows, Buffaloes & Calves',
      price: 320,
      mrp: 400,
      rating: 4.8,
      reviewCount: 246,
      deliveryEta: 'Express Vet Delivery • Tomorrow, 9 AM',
      sellerName: 'Pune Livestock Vet Distributors',
      imageUrl:
          'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_better_care.png',
      accentColor: Color(0xFFDC2626),
      icon: Icons.medication_rounded,
      restockDelta: 25,
    ),
    GoshalaSupplyProduct(
      id: 'MED-003',
      mode: GoshalaStoreMode.medicines,
      name: 'Ivermectin + Albendazole Vet Dewormer',
      brand: 'BioGuard Animal Health',
      category: 'Dewormers',
      packSize: '1 Litre Oral Suspension Can',
      description:
          'Dual-action veterinary deworming & ectoparasite suspension controlling gastrointestinal roundworms, liver flukes, lungworms, ticks, and mange mites across the shelter herd.',
      highlights: [
        'Broad-spectrum internal + external parasite protection',
        '1 Litre herd economy pack treats up to 20 adult cattle',
        'Safe quarterly preventive deworming for Goshalas',
      ],
      specs: {
        'Composition': 'Albendazole 25 mg + Ivermectin 1 mg / ml',
        'Pack Size': '1000 ml Measuring Can',
        'Dosage': '1 ml per 10 kg body weight orally',
        'Schedule': 'Every 90 Days / New Intake',
      },
      suitableFor: 'Cows, Buffaloes, Calves & Goats',
      price: 680,
      mrp: 850,
      rating: 4.9,
      reviewCount: 192,
      deliveryEta: 'Free Delivery • Tomorrow, 11 AM',
      sellerName: 'BioGuard Direct Vet Store',
      imageUrl:
          'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_healthier_animals.png',
      accentColor: Color(0xFF7C3AED),
      icon: Icons.shield_outlined,
      restockDelta: 30,
    ),
    GoshalaSupplyProduct(
      id: 'MED-004',
      mode: GoshalaStoreMode.medicines,
      name: 'Povidone-Iodine Antiseptic Wound & Hoof Spray Kit',
      brand: 'TraumaVet Aid',
      category: 'Wound Care',
      packSize: '3x 200 ml Sprays + Gauze Rolls',
      description:
          'Veterinary antiseptic spray & herbal fly-repellent dressing kit formulated for road-rescue injuries, hoof wounds, Lumpy Skin nodules, and maggot wound prevention.',
      highlights: [
        'Instant antimicrobial wound barrier + fly repellent',
        'Includes sterile cotton bandages & hoof dressing wraps',
        'Non-stinging topical spray for rescued stray cattle',
      ],
      specs: {
        'Composition': 'Povidone-Iodine 5% + Neem & Eucalyptus Oil',
        'Pack Size': '3 x 200 ml Aerosol + 6 Gauze Rolls',
        'Application': 'Topical 2–3 times daily',
        'Category': 'OTC Shelter First-Aid',
      },
      suitableFor: 'All Rescued & Injured Animals',
      price: 410,
      mrp: 520,
      rating: 4.9,
      reviewCount: 274,
      deliveryEta: 'Express Vet Delivery • Today, 8 PM',
      sellerName: 'Khed Authorized Vet Pharmacy',
      imageUrl:
          'https://images.unsplash.com/photo-1603398938378-e54eab446dde?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_preventive_care.png',
      accentColor: Color(0xFF059669),
      icon: Icons.healing_rounded,
      restockDelta: 20,
    ),
    GoshalaSupplyProduct(
      id: 'MED-005',
      mode: GoshalaStoreMode.medicines,
      name: 'Oral Calcium + Vitamin D3 & B12 Vet Tonic',
      brand: 'CalciVet Gold',
      category: 'Tonics & Vaccines',
      packSize: '5 Litre Shelter Can',
      description:
          'Chelated ionic calcium gel enriched with Phosphorus, Vitamin D3, and B12 to prevent milk fever, treat postpartum weakness, and accelerate recovery in malnourished cattle.',
      highlights: [
        'High-absorption ionic calcium & herbal galactagogues',
        'Strengthens bones & restores appetite in weak cows',
        '5 Litre bulk Goshala dispenser can with measuring cup',
      ],
      specs: {
        'Composition': 'Calcium 1650 mg + Phos 850 mg + Vit D3/B12',
        'Pack Size': '5 Litre Jerry Can',
        'Dosage': '100 ml daily for 10 days',
        'Shelf Life': '24 Months',
      },
      suitableFor: 'Milking, Pregnant & Weak Cattle',
      price: 790,
      mrp: 960,
      rating: 4.8,
      reviewCount: 158,
      deliveryEta: 'Free Delivery • Tomorrow, 1 PM',
      sellerName: 'CalciVet Direct Distributors',
      imageUrl:
          'https://images.unsplash.com/photo-1585435557343-3b092031a831?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_better_care.png',
      accentColor: Color(0xFFD97706),
      icon: Icons.local_drink_outlined,
      restockDelta: 25,
    ),
    GoshalaSupplyProduct(
      id: 'MED-006',
      mode: GoshalaStoreMode.medicines,
      name: 'FMD + HS Preventive Vaccine Cold-Chain Pack',
      brand: 'BharatVet Immunologics',
      category: 'Tonics & Vaccines',
      packSize: '30 Dose Vial (Ice-Box Delivery)',
      description:
          'Combined Foot-and-Mouth Disease (FMD) and Haemorrhagic Septicaemia (HS) inactivated veterinary vaccine delivered strictly in 2°C–8°C validated gel-pack cold chain.',
      highlights: [
        'Protects entire Goshala herd against seasonal FMD/HS',
        'Temperature-monitored 2°C–8°C cold-chain courier',
        'Batch certificate included for digital health passport',
      ],
      specs: {
        'Doses': '30 Animal Doses per Vial',
        'Cold Chain': '2°C – 8°C Gel Ice Box',
        'Administration': 'By Registered Vet Doctor',
        'Booster': 'Every 6 Months',
      },
      suitableFor: 'Cows, Buffaloes & Calves (>4 Months)',
      price: 540,
      mrp: 650,
      rating: 4.9,
      reviewCount: 112,
      deliveryEta: 'Cold-Chain Delivery • Tomorrow, 10 AM',
      sellerName: 'Maharashtra Vet Vaccine Depot',
      imageUrl:
          'https://images.unsplash.com/photo-1579154204601-01588f351e67?auto=format&fit=crop&w=400&q=80',
      fallbackAsset: 'assets/images/onboarding_healthier_animals.png',
      accentColor: Color(0xFF0F766E),
      icon: Icons.medical_services_outlined,
      restockDelta: 30,
      requiresVetRx: true,
    ),
  ];

  final Map<String, GoshalaCartItem> _cart = {};
  final List<GoshalaSupplyOrder> _orders = [];

  List<GoshalaSupplyProduct> productsFor(GoshalaStoreMode mode) =>
      mode == GoshalaStoreMode.food ? foodCatalog : medicineCatalog;

  List<GoshalaCartItem> cartItemsFor(GoshalaStoreMode mode) => _cart.values
      .where((item) => item.product.mode == mode && item.quantity > 0)
      .toList();

  int cartCountFor(GoshalaStoreMode mode) => cartItemsFor(mode)
      .fold<int>(0, (sum, item) => sum + item.quantity);

  int quantityOf(String productId) => _cart[productId]?.quantity ?? 0;

  List<GoshalaSupplyOrder> ordersFor(GoshalaStoreMode mode) =>
      _orders.where((o) => o.mode == mode).toList();

  List<GoshalaSupplyOrder> get allOrders => List.unmodifiable(_orders);

  void addToCart(GoshalaSupplyProduct product) {
    final existing = _cart[product.id];
    if (existing != null) {
      existing.quantity++;
    } else {
      _cart[product.id] = GoshalaCartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  void incrementQty(String productId) {
    final existing = _cart[productId];
    if (existing != null) {
      existing.quantity++;
      notifyListeners();
    }
  }

  void decrementQty(String productId) {
    final existing = _cart[productId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _cart.remove(productId);
    } else {
      existing.quantity--;
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void clearCartFor(GoshalaStoreMode mode) {
    _cart.removeWhere((_, item) => item.product.mode == mode);
    notifyListeners();
  }

  /// Submits a server-persisted supply request through Spring Boot.
  /// No payment is captured and local shelter stock is never mutated here.
  Future<GoshalaSupplyOrder> submitSupplyRequest({
    required GoshalaStoreMode mode,
    required List<GoshalaCartItem> items,
    required String recipientName,
    required String deliveryAddress,
    required String phone,
    bool clearModeCart = true,
    BackendGoshalaRepository? backendRepository,
  }) async {
    final repo = backendRepository ?? BackendGoshalaRepository();
    final created = await repo.createSupplyRequest(
      mode: mode == GoshalaStoreMode.food ? 'FOOD' : 'MEDICINES',
      items: items
          .map(
            (i) => <String, Object?>{
              'productId': i.product.id,
              'name': i.product.name,
              'packSize': i.product.packSize,
              'quantity': i.quantity,
            },
          )
          .toList(growable: false),
      recipientName: recipientName.trim(),
      deliveryAddress: deliveryAddress.trim(),
      phone: phone.trim(),
    );

    final request = GoshalaSupplyOrder.fromBackend(created);
    _orders.removeWhere((existing) => existing.orderId == request.orderId);
    _orders.insert(0, request);
    if (clearModeCart) {
      clearCartFor(mode);
    }
    notifyListeners();
    return request;
  }

  Future<List<GoshalaSupplyOrder>> loadSupplyRequestsFromBackend({
    required GoshalaStoreMode mode,
    BackendGoshalaRepository? backendRepository,
  }) async {
    final repo = backendRepository ?? BackendGoshalaRepository();
    final rows = await repo.getSupplyRequests(
      mode: mode == GoshalaStoreMode.food ? 'FOOD' : 'MEDICINES',
    );
    final loaded = rows.map(GoshalaSupplyOrder.fromBackend).toList(growable: false);
    _orders
      ..removeWhere((existing) => existing.mode == mode)
      ..addAll(loaded);
    notifyListeners();
    return loaded;
  }

  Future<GoshalaSupplyOrder> cancelSupplyRequest({
    required String requestId,
    BackendGoshalaRepository? backendRepository,
  }) async {
    final repo = backendRepository ?? BackendGoshalaRepository();
    final updatedRow = await repo.cancelSupplyRequest(requestId);
    final updated = GoshalaSupplyOrder.fromBackend(updatedRow);
    final idx = _orders.indexWhere((o) => o.orderId == requestId);
    if (idx >= 0) {
      _orders[idx] = updated;
    } else {
      _orders.insert(0, updated);
    }
    notifyListeners();
    return updated;
  }

  @visibleForTesting
  void resetForTesting() {
    _cart.clear();
    _orders.clear();
    notifyListeners();
  }
}
