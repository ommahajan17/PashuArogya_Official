import 'package:material_ui/material_ui.dart';

import '../animals/animal.dart';
import '../app/brand.dart';
import '../../Services/backend_veterinary_repository.dart';
import 'farmer_location_model.dart';

class VetCaseHistoryEntry {
  const VetCaseHistoryEntry({
    required this.date,
    required this.title,
    required this.doctor,
    required this.medication,
    required this.outcome,
  });

  final String date;
  final String title;
  final String doctor;
  final String medication;
  final String outcome;
}

class VetDifferentialCondition {
  const VetDifferentialCondition({
    required this.name,
    required this.confidence,
  });

  final String name;
  final int confidence;
}

/// Complete clinical case payload used across Cases, Dashboard handoffs,
/// and the dedicated VetCaseDetailScreen.
class VetCaseDetailData {
  const VetCaseDetailData({
    required this.id,
    required this.animalName,
    required this.species,
    required this.breed,
    required this.age,
    required this.gender,
    required this.tag,
    required this.category,
    required this.triage,
    required this.riskColor,
    required this.reportedTime,
    required this.imageAsset,
    required this.keyObservations,
    required this.aiConfidence,
    required this.possibleCondition,
    required this.differentials,
    required this.farmerDescription,
    required this.aiObservation,
    required this.recommendedProtocol,
    required this.vitals,
    required this.historyEntries,
    required this.location,
    this.knowledgeItemId,
    this.caseStatus = 'Active Review',
    this.assignmentId,
    this.assignmentStatus,
  });

  final String id;
  final String animalName;
  final String species;
  final String breed;
  final String age;
  final String gender;
  final String tag;
  final String category;
  final String triage;
  final Color riskColor;
  final String reportedTime;
  final String imageAsset;
  final List<String> keyObservations;
  final int aiConfidence;
  final String possibleCondition;
  final List<VetDifferentialCondition> differentials;
  final String farmerDescription;
  final String aiObservation;
  final String recommendedProtocol;
  final Map<String, String> vitals;
  final List<VetCaseHistoryEntry> historyEntries;
  final FarmerLocation location;
  final String? knowledgeItemId;
  final String caseStatus;
  final String? assignmentId;
  final String? assignmentStatus;

  factory VetCaseDetailData.fromBackend({
    required Map<String, Object?> caseData,
    required Map<String, Object?> animalData,
    required List<Map<String, Object?>> symptoms,
    String? assignmentId,
    String? assignmentStatus,
    Map<String, Object?>? assignmentData,
  }) {
    final status = caseData['status']?.toString() ?? 'UNKNOWN';
    final priority = caseData['priority']?.toString() ?? 'NORMAL';
    final riskLevel = caseData['riskLevel']?.toString() ?? 'UNKNOWN';
    final createdAt = DateTime.tryParse(
      caseData['createdAt']?.toString() ?? '',
    );
    final observations = symptoms
        .map((item) => item['label']?.toString() ?? item['symptom_label']?.toString())
        .whereType<String>()
        .where((label) => label.trim().isNotEmpty)
        .toList();
    final animalName = animalData['name']?.toString().trim();
    final animalCode = animalData['animalCode']?.toString().trim();
    final species = animalData['species']?.toString().trim();
    final breed = animalData['breed']?.toString().trim();
    final sex = animalData['sex']?.toString().trim();
    final age = animalData['approximateAge']?.toString().trim();
    final caseId = caseData['id']?.toString() ?? '';
    final farmerName = assignmentData?['farmer_name']?.toString().trim();
    final farmerMobile = assignmentData?['farmer_mobile']?.toString().trim();
    final farmerVillage = assignmentData?['farmer_village']?.toString().trim();
    final farmerDistrict = assignmentData?['farmer_district']?.toString().trim();
    final farmerLat = (assignmentData?['farmer_latitude'] as num?)?.toDouble() ?? 0.0;
    final farmerLng = (assignmentData?['farmer_longitude'] as num?)?.toDouble() ?? 0.0;
    final locationParts = [
      if (farmerVillage != null && farmerVillage.isNotEmpty) farmerVillage,
      if (farmerDistrict != null && farmerDistrict.isNotEmpty) farmerDistrict,
    ];
    final locationLabel = locationParts.isNotEmpty
        ? locationParts.join(', ')
        : 'Location unavailable';

    return VetCaseDetailData(
      id: caseId,
      animalName: animalName?.isNotEmpty == true
          ? animalName!
          : animalCode?.isNotEmpty == true
          ? animalCode!
          : 'Unnamed animal',
      species: species?.isNotEmpty == true ? species! : 'Unknown',
      breed: breed?.isNotEmpty == true ? breed! : 'Unknown',
      age: age?.isNotEmpty == true ? age! : 'Unknown',
      gender: sex?.isNotEmpty == true ? sex! : 'Unknown',
      tag: animalCode?.isNotEmpty == true ? animalCode! : caseId,
      category: _categoryForStatus(status, priority),
      triage: riskLevel == 'UNKNOWN' ? status : riskLevel,
      riskColor: _colorForRisk(riskLevel),
      reportedTime: createdAt == null
          ? 'Server timestamp unavailable'
          : _formatDate(createdAt),
      imageAsset: 'assets/images/onboarding_better_care.png',
      keyObservations: observations,
      aiConfidence: 0,
      possibleCondition: 'Pending veterinarian assessment',
      differentials: const [],
      farmerDescription:
          caseData['chiefComplaint']?.toString() ?? 'No complaint supplied.',
      aiObservation: 'No server AI report loaded.',
      recommendedProtocol:
          'No veterinarian-authorized treatment plan is on file.',
      vitals: const {},
      historyEntries: const [],
      location: FarmerLocation(
        farmerName: (farmerName != null && farmerName.isNotEmpty)
            ? farmerName
            : 'Livestock Owner',
        village: locationLabel,
        fullAddress: locationLabel,
        landmark: 'Not provided',
        phone: (farmerMobile != null && farmerMobile.isNotEmpty)
            ? farmerMobile
            : 'Not provided',
        latitude: farmerLat,
        longitude: farmerLng,
        animalSummary: '${species ?? 'Animal'} • ${animalCode ?? caseId}',
        caseId: caseId,
        urgencyLabel: riskLevel,
        accentColor: _colorForRisk(riskLevel),
        approachRoad: 'Not provided',
      ),
      caseStatus: status,
      assignmentId: assignmentId,
      assignmentStatus: assignmentStatus,
    );
  }

  static String _categoryForStatus(String status, String priority) {
    if (priority == 'EMERGENCY' || status == 'EMERGENCY') {
      return 'Emergency';
    }
    if (status == 'ASSIGNED') return 'Assigned';
    if (status == 'IN_CONSULTATION' ||
        status == 'TREATMENT' ||
        status == 'FOLLOW_UP') {
      return 'Active';
    }
    return 'New Handoffs';
  }

  static Color _colorForRisk(String riskLevel) {
    if (riskLevel == 'EMERGENCY' || riskLevel == 'HIGH') {
      return Colors.redAccent;
    }
    if (riskLevel == 'MODERATE') return Brand.amber;
    return Brand.green;
  }

  static String _formatDate(DateTime date) {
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
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  String get animalSubtitle => '$species • $age • $gender';
  String get animalDisplayTitle => '$animalName ($breed)';

  VetCaseDetailData copyWith({
    String? caseStatus,
    String? triage,
    Color? riskColor,
    int? aiConfidence,
    String? possibleCondition,
    List<VetDifferentialCondition>? differentials,
    List<String>? keyObservations,
    String? aiObservation,
    String? recommendedProtocol,
    Map<String, String>? vitals,
    String? assignmentStatus,
  }) {
    return VetCaseDetailData(
      id: id,
      animalName: animalName,
      species: species,
      breed: breed,
      age: age,
      gender: gender,
      tag: tag,
      category: category,
      triage: triage ?? this.triage,
      riskColor: riskColor ?? this.riskColor,
      reportedTime: reportedTime,
      imageAsset: imageAsset,
      keyObservations: keyObservations ?? this.keyObservations,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      possibleCondition: possibleCondition ?? this.possibleCondition,
      differentials: differentials ?? this.differentials,
      farmerDescription: farmerDescription,
      aiObservation: aiObservation ?? this.aiObservation,
      recommendedProtocol: recommendedProtocol ?? this.recommendedProtocol,
      vitals: vitals ?? this.vitals,
      historyEntries: historyEntries,
      location: location,
      knowledgeItemId: knowledgeItemId,
      caseStatus: caseStatus ?? this.caseStatus,
      assignmentId: assignmentId,
      assignmentStatus: assignmentStatus ?? this.assignmentStatus,
    );
  }

  /// Builds an [Animal] profile record for seamless handoff to [AnimalProfileScreen].
  Animal toAnimalModel() {
    return Animal(
      id: 'PA-$tag',
      name: animalName,
      species: species,
      breed: breed,
      age: age,
      gender: gender,
      tagNumber: tag,
      status: category == 'Emergency' ? 'Needs Attention' : 'Under Observation',
      lastVaccine: 'FMD & HS • Up to date',
      lastDeworming: 'Albendazole • Recorded',
      dailyMilk: species == 'Goat' ? 1.5 : 10.0,
      calvingCount: gender == 'Female' ? 2 : 0,
      calvesRecords: gender == 'Female' ? '2 healthy calvings logged' : 'N/A',
      lactationStage: gender == 'Female' ? 'Mid Lactation' : 'N/A',
      pregnancyStatus: 'Non-Pregnant',
      notes: '$possibleCondition ($triage) — $farmerDescription',
      activities: historyEntries
          .map(
            (h) => AnimalActivity(
              title: '${h.title} — ${h.medication}',
              date: h.date,
              status: h.outcome,
              type: ActivityType.vetRecord,
            ),
          )
          .toList(),
    );
  }
}

/// Shared clinical cases repository backing both VetCasesScreen and VetDashboardScreen.
class VetClinicalCaseRepository {
  VetClinicalCaseRepository._();

  static final List<VetCaseDetailData> _defaultCases = [
    const VetCaseDetailData(
      id: 'CASE-1025',
      animalName: 'Shyam',
      species: 'Buffalo',
      breed: 'Murrah Buffalo',
      age: '5 years',
      gender: 'Male',
      tag: 'MH-CHK-8842',
      category: 'Emergency',
      triage: 'CRITICAL EMERGENCY',
      riskColor: Colors.redAccent,
      reportedTime: '15 mins ago',
      imageAsset: 'assets/images/onboarding_better_care.png',
      keyObservations: [
        'Severe hind-left joint swelling detected',
        'Refusal to bear weight / acute lameness',
        'Elevated local warmth & pain response',
      ],
      aiConfidence: 89,
      possibleCondition: 'Acute Septic Arthritis / Hoof Abscess',
      differentials: [
        VetDifferentialCondition(
          name: 'Acute Septic Arthritis / Hoof Abscess',
          confidence: 89,
        ),
        VetDifferentialCondition(
          name: 'Interdigital Necrobacillosis (Foot Rot)',
          confidence: 8,
        ),
        VetDifferentialCondition(name: 'Traumatic Joint Sprain', confidence: 3),
      ],
      farmerDescription: 'Severe lameness in hind left leg since morning, acute joint swelling, buffalo refusing to stand or walk to milking shed.',
      aiObservation: 'AI gait & thermal model detected 89% probability of acute septic arthritis or deep hoof abscess requiring urgent parenteral antibiotics and dressing.',
      recommendedProtocol: 'Inj. Ceftiofur Sodium 2.2 mg/kg IM + Inj. Meloxicam 0.5 mg/kg IM for 5 days. Antiseptic hoof lavage with 5% Copper Sulphate & sterile dressing. Milk withdrawal: 5 days.',
      vitals: {
        'Rectal Temp': '103.8°F',
        'Heart Rate': '78 bpm',
        'Activity': '-55% drop',
        'Feed Intake': 'Low (40%)',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '14 Oct 2026',
          title: 'HS & BQ Annual Vaccination',
          doctor: 'Dr. Priya Sharma',
          medication: 'Raksha Biovac 2 ml SC',
          outcome: 'Completed',
        ),
        VetCaseHistoryEntry(
          date: '02 Sep 2026',
          title: 'Routine Hoof Trimming & Deworming',
          doctor: 'Dr. Rajesh Deshmukh',
          medication: 'Fenbendazole 3g oral bolus',
          outcome: 'Healthy',
        ),
      ],
      location: FarmerLocationDirectory.sureshMore,
      knowledgeItemId: 'fmd',
    ),
    const VetCaseDetailData(
      id: 'CASE-1028',
      animalName: 'Laxmi',
      species: 'Cow',
      breed: 'HF Crossbred Cow',
      age: '4 years',
      gender: 'Female',
      tag: 'MH-MNC-3310',
      category: 'Emergency',
      triage: 'CRITICAL EMERGENCY',
      riskColor: Colors.redAccent,
      reportedTime: '35 mins ago',
      imageAsset: 'assets/images/onboarding_healthier_animals.png',
      keyObservations: [
        'Subnormal body temperature (97.4°F)',
        'Sternal recumbency with S-shaped neck curve',
        'Cold extremities & dilated pupils',
      ],
      aiConfidence: 93,
      possibleCondition: 'Post-Parturient Hypocalcemia (Milk Fever)',
      differentials: [
        VetDifferentialCondition(
          name: 'Post-Parturient Hypocalcemia (Milk Fever)',
          confidence: 93,
        ),
        VetDifferentialCondition(
          name: 'Hypomagnesemia (Grass Tetany)',
          confidence: 5,
        ),
        VetDifferentialCondition(name: 'Acute Toxic Mastitis', confidence: 2),
      ],
      farmerDescription: 'Calved 18 hours ago, suddenly collapsed in barn with cold ears, neck kinked to flank, unable to rise.',
      aiObservation: 'High probability (93%) of Stage II Milk Fever. Immediate slow IV Calcium Borogluconate 25% administration with cardiac auscultation required.',
      recommendedProtocol: 'Calcium Borogluconate 25% 450 ml warmed to body temp via slow IV (15-20 mins) monitoring heart rate + oral calcium gel follow-up at 12 hrs. Zero milk withdrawal.',
      vitals: {
        'Rectal Temp': '97.4°F',
        'Heart Rate': '92 bpm (weak)',
        'Posture': 'Recumbent',
        'Calving': '18 hrs ago',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '05 Dec 2026',
          title: 'Normal Calving (3rd Lactation)',
          doctor: 'Farmer Logged',
          medication: 'Mineral & Calcium tonic started',
          outcome: 'Monitored',
        ),
        VetCaseHistoryEntry(
          date: '19 Aug 2026',
          title: 'Dry Cow Mastitis Therapy',
          doctor: 'Dr. Priya Sharma',
          medication: 'Intramammary Cephalonium tube',
          outcome: 'Completed',
        ),
      ],
      location: FarmerLocationDirectory.ganpatRao,
      knowledgeItemId: 'milk_fever',
    ),
    const VetCaseDetailData(
      id: 'CASE-1031',
      animalName: 'Champa',
      species: 'Goat',
      breed: 'Osmanabadi Goat',
      age: '2 years',
      gender: 'Female',
      tag: 'MH-KHD-9921',
      category: 'Emergency',
      triage: 'EMERGENCY',
      riskColor: Colors.redAccent,
      reportedTime: '1 hour ago',
      imageAsset: 'assets/images/onboarding_preventive_care.png',
      keyObservations: [
        'Acute left flank distension (drum sound)',
        'Rapid laboured abdominal breathing',
        'Restlessness & refusal to ruminate',
      ],
      aiConfidence: 91,
      possibleCondition: 'Acute Ruminal Tympany (Frothy Bloat)',
      differentials: [
        VetDifferentialCondition(
          name: 'Acute Ruminal Tympany (Frothy Bloat)',
          confidence: 91,
        ),
        VetDifferentialCondition(name: 'Free-Gas Rumen Bloat', confidence: 7),
        VetDifferentialCondition(name: 'Ruminal Acidosis', confidence: 2),
      ],
      farmerDescription: 'Left side of stomach swelled rapidly after grazing wet green lucerne fodder, goat breathing fast and stamping feet.',
      aiObservation: 'Acute ruminal tympany / frothy bloat detected. High asphyxia risk within 2 hours; immediate anti-foaming drench or stomach tubing advised.',
      recommendedProtocol: 'Bloat-ex / Simethicone + Poloxalene 40-50 ml oral drench + stomach tube decompression. Keep animal standing uphill; withhold lush green fodder for 24 hrs.',
      vitals: {
        'Rectal Temp': '102.2°F',
        'Resp. Rate': '48 /min (high)',
        'Rumen': 'Severe tympany',
        'Appetite': 'Absent',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '11 Nov 2026',
          title: 'PPR & Enterotoxemia Booster',
          doctor: 'Dr. Priya Sharma',
          medication: 'Raksha ET + PPR vaccine',
          outcome: 'Completed',
        ),
      ],
      location: FarmerLocationDirectory.sunitaShinde,
      knowledgeItemId: 'bloat',
    ),
    const VetCaseDetailData(
      id: 'CASE-1024',
      animalName: 'Gauri',
      species: 'Cow',
      breed: 'Crossbred HF Cow',
      age: '3 years',
      gender: 'Female',
      tag: 'MH-KHD-4019',
      category: 'New Handoffs',
      triage: 'MODERATE RISK',
      riskColor: Brand.amber,
      reportedTime: 'Today 11:20 AM',
      imageAsset: 'assets/images/onboarding_healthier_animals.png',
      keyObservations: [
        'Skin lesion detected on neck & flank',
        'Reduced activity (-30% daily movement)',
        'Mild fever (103.2°F reported)',
      ],
      aiConfidence: 82,
      possibleCondition: 'Lumpy Skin Disease (LSD)',
      differentials: [
        VetDifferentialCondition(
          name: 'Lumpy Skin Disease (LSD)',
          confidence: 82,
        ),
        VetDifferentialCondition(
          name: 'Bovine Herpesvirus-2 (Pseudo-LSD)',
          confidence: 12,
        ),
        VetDifferentialCondition(
          name: 'Insect Bite Hypersensitivity',
          confidence: 6,
        ),
      ],
      farmerDescription: 'Small bumps on skin, bilateral nasal discharge, reduced eating since 2 days and lower milk yield.',
      aiObservation: 'Visual lesion detector + fever signature indicates 82% probability of early Lumpy Skin Disease (LSD). Isolate animal & initiate supportive antibiotic/NSAID therapy.',
      recommendedProtocol: 'Isolate affected cow immediately. Inj. Oxytetracycline LA 20 mg/kg deep IM + Inj. Meloxicam 0.5 mg/kg IM + Chlorpheniramine Maleate + topical antiseptic spray on nodules.',
      vitals: {
        'Rectal Temp': '103.2°F',
        'Milk Yield': '7.2 L (-28%)',
        'Activity': '-30% drop',
        'Feed Intake': 'Reduced',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '22 Sep 2026',
          title: 'FMD Bi-Annual Vaccination',
          doctor: 'Dr. Priya Sharma',
          medication: 'Raksha Ovac Trivalent 2 ml IM',
          outcome: 'Completed',
        ),
        VetCaseHistoryEntry(
          date: '15 Jul 2026',
          title: 'Routine Deworming & Mineral Check',
          doctor: 'Dr. Priya Sharma',
          medication: 'Albendazole 1500 mg + Chelated Minerals',
          outcome: 'Healthy',
        ),
      ],
      location: FarmerLocationDirectory.rajendraPatil,
      knowledgeItemId: 'lsd',
    ),
    const VetCaseDetailData(
      id: 'CASE-1029',
      animalName: 'Kaveri',
      species: 'Cow',
      breed: 'Gir Cow',
      age: '3 years',
      gender: 'Female',
      tag: 'MH-ALN-1028',
      category: 'New Handoffs',
      triage: 'MODERATE RISK',
      riskColor: Brand.amber,
      reportedTime: 'Today 09:40 AM',
      imageAsset: 'assets/images/onboarding_better_care.png',
      keyObservations: [
        'Purulent vulval discharge (Day 12 post-calving)',
        'Mild straining & arched tail posture',
        'Mild low-grade fever (102.8°F)',
      ],
      aiConfidence: 85,
      possibleCondition: 'Clinical Endometritis / Retained Lochia',
      differentials: [
        VetDifferentialCondition(
          name: 'Clinical Endometritis / Retained Lochia',
          confidence: 85,
        ),
        VetDifferentialCondition(
          name: 'Cervicitis / Vaginal Trauma',
          confidence: 11,
        ),
        VetDifferentialCondition(
          name: 'Normal Involution Delay',
          confidence: 4,
        ),
      ],
      farmerDescription: 'Day 12 post-calving white-yellow discharge noticed while sitting, mild straining, feed intake still normal.',
      aiObservation: 'Clinical endometritis / retained lochial fluids likely. Uterine lavage with normal saline and intrauterine antibiotic infusion recommended.',
      recommendedProtocol: 'Intrauterine Cephalexin / Ciprofloxacin-Tinidazole infusion (60 ml) for 3 days + oral herbal uterine cleanser (Exapar 50 ml BID for 5 days).',
      vitals: {
        'Rectal Temp': '102.8°F',
        'Post-Calving': 'Day 12',
        'Feed Intake': 'Normal',
        'Milk Yield': '9.5 L/day',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '24 Nov 2026',
          title: 'Assisted Calving Delivery',
          doctor: 'Dr. Priya Sharma',
          medication: 'Oxytocin 20 IU + Calcium oral',
          outcome: 'Delivered',
        ),
      ],
      location: FarmerLocationDirectory.balasahebThite,
      knowledgeItemId: 'mastitis',
    ),
    const VetCaseDetailData(
      id: 'CASE-1030',
      animalName: 'Radha',
      species: 'Cow',
      breed: 'Sahiwal Heifer',
      age: '1.5 years',
      gender: 'Female',
      tag: 'MH-RJN-7734',
      category: 'Assigned',
      triage: 'ASSIGNED CARE',
      riskColor: Color(0xFF2563EB),
      reportedTime: 'Yesterday 04:15 PM',
      imageAsset: 'assets/images/onboarding_preventive_care.png',
      keyObservations: [
        'Rough dull hair coat & potbelly contour',
        'Pale conjunctival mucous membranes',
        'Slower weight gain than herd average',
      ],
      aiConfidence: 86,
      possibleCondition: 'Parasitic Gastroenteritis / Helminthiasis',
      differentials: [
        VetDifferentialCondition(
          name: 'Parasitic Gastroenteritis / Helminthiasis',
          confidence: 86,
        ),
        VetDifferentialCondition(
          name: 'Trace Mineral Deficiency (Cu/Co)',
          confidence: 10,
        ),
        VetDifferentialCondition(
          name: 'Subclinical Coccidiosis',
          confidence: 4,
        ),
      ],
      farmerDescription: 'Heifer looks weak with rough hair coat, slightly swollen belly and pale eye lining despite eating green fodder.',
      aiObservation: 'Heavy parasitic gastroenteritis suspected. Broad-spectrum anthelmintic drench plus liver tonic & mineral mixture advised.',
      recommendedProtocol: 'Fenbendazole + Ivermectin oral bolus (weight-adjusted) single dose, repeat after 21 days + Liver tonic 20 ml daily + Chelated mineral mixture 30g/day.',
      vitals: {
        'Rectal Temp': '101.4°F',
        'Conjunctiva': 'Pale',
        'Body Score': '2.2 / 5',
        'Appetite': 'Moderate',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '05 Aug 2026',
          title: 'Calfhood Brucellosis Vaccination',
          doctor: 'Govt. Vet Camp',
          medication: 'Strain 19 vaccine SC',
          outcome: 'Completed',
        ),
      ],
      location: FarmerLocationDirectory.vitthalPawar,
      knowledgeItemId: 'deworming',
    ),
    const VetCaseDetailData(
      id: 'CASE-1026',
      animalName: 'Rani',
      species: 'Cow',
      breed: 'Gir Heifer',
      age: '2 years',
      gender: 'Female',
      tag: 'MH-SHR-5021',
      category: 'Active',
      triage: 'ROUTINE FOLLOW-UP',
      riskColor: Brand.green,
      reportedTime: 'Yesterday 02:00 PM',
      imageAsset: 'assets/images/onboarding_healthier_animals.png',
      keyObservations: [
        'Clean dry wound bed with healthy granulation',
        'Normal weight-bearing gait restored',
        'Afebrile & strong appetite (101.2°F)',
      ],
      aiConfidence: 94,
      possibleCondition: 'Post-Surgical Stifle Wound Recovery',
      differentials: [
        VetDifferentialCondition(
          name: 'Healthy Secondary Wound Healing',
          confidence: 94,
        ),
        VetDifferentialCondition(
          name: 'Mild Surface Scab Irritation',
          confidence: 6,
        ),
      ],
      farmerDescription: 'Day 5 follow-up after deep wound dressing on right stifle joint. Wound is dry, no pus, heifer walking comfortably.',
      aiObservation: 'Healing on track (94% healthy granulation score). Discontinue parenteral antibiotic and continue topical antiseptic fly-repellent spray.',
      recommendedProtocol: 'Discontinue injectable antibiotic. Clean gently with Povidone-Iodine 5% + apply Lorexane / Topicure herbal spray twice daily for 5 days.',
      vitals: {
        'Rectal Temp': '101.2°F',
        'Wound Status': 'Dry / Granulating',
        'Activity': 'Normal',
        'Appetite': 'Good (100%)',
      },
      historyEntries: [
        VetCaseHistoryEntry(
          date: '01 Dec 2026',
          title: 'Stifle Joint Wound Suturing & Dressing',
          doctor: 'Dr. Priya Sharma',
          medication: 'Inj. Streptopenicillin + Meloxicam',
          outcome: 'Recovering',
        ),
      ],
      location: FarmerLocationDirectory.dattatrayJadhav,
      knowledgeItemId: 'vaccination',
    ),
  ];

  /// Reactive assigned clinical cases list. When empty, doctor screens
  /// automatically render the Empty State ("No cases yet").
  static final ValueNotifier<List<VetCaseDetailData>> casesNotifier =
      ValueNotifier<List<VetCaseDetailData>>(const <VetCaseDetailData>[]);

  static Future<List<VetCaseDetailData>> Function()? _loaderOverride;

  /// Current list of clinical cases assigned to the veterinarian.
  static List<VetCaseDetailData> get allCases => casesNotifier.value;

  /// Replaces the currently assigned cases and notifies listening views.
  static void setAssignedCases(List<VetCaseDetailData> cases) {
    casesNotifier.value = List<VetCaseDetailData>.unmodifiable(cases);
  }

  /// Restores the default seeded clinical cases and clears any custom loader.
  static void resetDefaultCases() {
    _loaderOverride = null;
    casesNotifier.value = List<VetCaseDetailData>.unmodifiable(_defaultCases);
  }

  /// Fetches or refreshes clinical cases asynchronously. Throws if the
  /// backing data source fails so screens can present the Error State + Retry.
  static Future<List<VetCaseDetailData>> refreshCases() async {
    if (_loaderOverride != null) {
      final fetched = await _loaderOverride!();
      casesNotifier.value = List<VetCaseDetailData>.unmodifiable(fetched);
      return casesNotifier.value;
    }
    final repository = BackendVeterinaryRepository();
    final assignments = await repository.getAssignments();
    final loaded = <VetCaseDetailData>[];
    for (final assignment in assignments) {
      final caseId = assignment['case_id']?.toString();
      if (caseId == null || caseId.isEmpty) continue;
      final caseData = await repository.getCase(caseId);
      final animalId = caseData['animalId']?.toString();
      if (animalId == null || animalId.isEmpty) continue;
      final animalData = await repository.getAnimal(animalId);
      final symptoms = await repository.getSymptoms(caseId);
      loaded.add(
        VetCaseDetailData.fromBackend(
          caseData: caseData,
          animalData: animalData,
          symptoms: symptoms,
          assignmentId: assignment['assignment_id']?.toString(),
          assignmentStatus: assignment['assignment_status']?.toString(),
          assignmentData: assignment,
        ),
      );
    }
    casesNotifier.value = List<VetCaseDetailData>.unmodifiable(loaded);
    return casesNotifier.value;
  }

  @visibleForTesting
  static void setLoaderForTesting(
    Future<List<VetCaseDetailData>> Function()? loader,
  ) {
    _loaderOverride = loader;
  }

  static VetCaseDetailData findByIdOrFallback(String id) {
    for (final c in allCases) {
      if (c.id == id) return c;
    }
    if (allCases.isNotEmpty) return allCases.first;
    throw StateError('No server-backed assigned cases are available.');
  }
}
