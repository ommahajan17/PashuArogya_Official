import 'vet_case_detail_model.dart';

/// Represents a single prescribed medication entry on a veterinary E-Prescription.
class VetMedicationItem {
  const VetMedicationItem({
    required this.name,
    required this.dosage,
    required this.duration,
    this.iconTone = 'blue',
    this.instructions = '',
  });

  final String name;
  final String dosage;
  final String duration;

  /// One of: 'blue', 'amber', 'red', 'green'
  final String iconTone;
  final String instructions;

  VetMedicationItem copyWith({
    String? name,
    String? dosage,
    String? duration,
    String? iconTone,
    String? instructions,
  }) {
    return VetMedicationItem(
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      duration: duration ?? this.duration,
      iconTone: iconTone ?? this.iconTone,
      instructions: instructions ?? this.instructions,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'dosage': dosage,
        'duration': duration,
        'iconTone': iconTone,
        'instructions': instructions,
      };

  factory VetMedicationItem.fromJson(Map<String, dynamic> json) {
    return VetMedicationItem(
      name: (json['name'] ?? '').toString(),
      dosage: (json['dosage'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      iconTone: (json['iconTone'] ?? 'blue').toString(),
      instructions: (json['instructions'] ?? '').toString(),
    );
  }
}

/// Structured day-by-day treatment phase shown in the Treatment Plan tab.
class VetTreatmentStep {
  const VetTreatmentStep({
    required this.phase,
    required this.title,
    required this.details,
  });

  final String phase;
  final String title;
  final String details;

  Map<String, dynamic> toJson() => {
        'phase': phase,
        'title': title,
        'details': details,
      };

  factory VetTreatmentStep.fromJson(Map<String, dynamic> json) {
    return VetTreatmentStep(
      phase: (json['phase'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      details: (json['details'] ?? '').toString(),
    );
  }
}

/// Full verifiable veterinary E-Prescription & Treatment Plan payload shared
/// between doctor and farmer chat and saved to device storage as a PDF file.
class VetPrescription {
  const VetPrescription({
    required this.id,
    required this.caseId,
    required this.doctorId,
    required this.doctorName,
    this.doctorQualification = 'B.V.Sc & A.H • VCI Verified',
    required this.animalName,
    required this.animalSpecies,
    required this.animalTag,
    required this.farmerName,
    required this.condition,
    required this.medications,
    required this.notes,
    required this.treatmentSteps,
    this.withdrawalAdvisory =
        'Milk Withdrawal: 72 hrs after final antibiotic dose • Meat Withdrawal: 14 days',
    required this.createdAt,
  });

  final String id;
  final String caseId;
  final String doctorId;
  final String doctorName;
  final String doctorQualification;
  final String animalName;
  final String animalSpecies;
  final String animalTag;
  final String farmerName;
  final String condition;
  final List<VetMedicationItem> medications;
  final List<String> notes;
  final List<VetTreatmentStep> treatmentSteps;
  final String withdrawalAdvisory;
  final DateTime createdAt;

  VetPrescription copyWith({
    String? id,
    String? caseId,
    String? doctorId,
    String? doctorName,
    String? doctorQualification,
    String? animalName,
    String? animalSpecies,
    String? animalTag,
    String? farmerName,
    String? condition,
    List<VetMedicationItem>? medications,
    List<String>? notes,
    List<VetTreatmentStep>? treatmentSteps,
    String? withdrawalAdvisory,
    DateTime? createdAt,
  }) {
    return VetPrescription(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorQualification: doctorQualification ?? this.doctorQualification,
      animalName: animalName ?? this.animalName,
      animalSpecies: animalSpecies ?? this.animalSpecies,
      animalTag: animalTag ?? this.animalTag,
      farmerName: farmerName ?? this.farmerName,
      condition: condition ?? this.condition,
      medications: medications ?? this.medications,
      notes: notes ?? this.notes,
      treatmentSteps: treatmentSteps ?? this.treatmentSteps,
      withdrawalAdvisory: withdrawalAdvisory ?? this.withdrawalAdvisory,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Suggested PDF file name saved on device storage.
  String get pdfFileName {
    final safeAnimal = animalName.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final safeId = id.replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '');
    return 'PashuArogya_Rx_${safeAnimal}_$safeId.pdf';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'caseId': caseId,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorQualification': doctorQualification,
        'animalName': animalName,
        'animalSpecies': animalSpecies,
        'animalTag': animalTag,
        'farmerName': farmerName,
        'condition': condition,
        'medications': medications.map((m) => m.toJson()).toList(),
        'notes': notes,
        'treatmentSteps': treatmentSteps.map((s) => s.toJson()).toList(),
        'withdrawalAdvisory': withdrawalAdvisory,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VetPrescription.fromJson(Map<String, dynamic> json) {
    final medsRaw = (json['medications'] as List<dynamic>? ?? const []);
    final notesRaw = (json['notes'] as List<dynamic>? ?? const []);
    final stepsRaw = (json['treatmentSteps'] as List<dynamic>? ?? const []);

    return VetPrescription(
      id: (json['id'] ?? 'RX-0000').toString(),
      caseId: (json['caseId'] ?? '').toString(),
      doctorId: (json['doctorId'] ?? '').toString(),
      doctorName: (json['doctorName'] ?? 'Veterinarian').toString(),
      doctorQualification:
          (json['doctorQualification'] ?? '').toString(),
      animalName: (json['animalName'] ?? 'Livestock').toString(),
      animalSpecies: (json['animalSpecies'] ?? 'Cattle').toString(),
      animalTag: (json['animalTag'] ?? '').toString(),
      farmerName: (json['farmerName'] ?? 'Farmer').toString(),
      condition: (json['condition'] ?? 'Clinical Assessment').toString(),
      medications: medsRaw
          .map((e) => VetMedicationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      notes: notesRaw.map((e) => e.toString()).toList(),
      treatmentSteps: stepsRaw
          .map((e) => VetTreatmentStep.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      withdrawalAdvisory: (json['withdrawalAdvisory'] ??
              'Milk Withdrawal: 72 hrs after final antibiotic dose • Meat Withdrawal: 14 days')
          .toString(),
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  /// Generates a clinical E-Prescription pre-populated for the selected case.
  factory VetPrescription.fromCase(
    VetCaseDetailData caseData, {
    required String doctorName,
    String doctorId = 'VET-1029',
  }) {
    final condLower = caseData.possibleCondition.toLowerCase();
    final rxNumber = 'RX-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    List<VetMedicationItem> meds;
    List<String> clinicalNotes;
    List<VetTreatmentStep> planSteps;
    String withdrawal;

    if (condLower.contains('arthritis') || condLower.contains('hoof')) {
      meds = const [
        VetMedicationItem(
          name: 'Tab. Oxytetracycline',
          dosage: '1 tablet twice daily',
          duration: '5 days',
          iconTone: 'blue',
          instructions: 'Administer after morning and evening feeding',
        ),
        VetMedicationItem(
          name: 'Multivitamin Syrup',
          dosage: '10 ml once daily',
          duration: '7 days',
          iconTone: 'amber',
          instructions: 'Mix orally with drinking water or ration',
        ),
        VetMedicationItem(
          name: 'Mineral Mixture',
          dosage: '50 gm daily',
          duration: '30 days',
          iconTone: 'red',
          instructions: 'Blend uniformly with concentrate feed',
        ),
        VetMedicationItem(
          name: 'Apply Antiseptic Cream',
          dosage: 'Twice daily',
          duration: '7 days',
          iconTone: 'amber',
          instructions: 'Clean affected hoof/joint with dilute antiseptic wash first',
        ),
      ];
      clinicalNotes = const [
        'Maintain hygiene and clean dry shelter bedding. Avoid wet mud.',
        'Monitor gait, swelling & temperature for 7 days and share photos in chat.',
      ];
      planSteps = const [
        VetTreatmentStep(
          phase: 'Days 1–2',
          title: 'Acute Infection & Pain Control',
          details:
              'Start full-dose antibiotic & analgesic course. Keep animal on soft dry bedding and limit walking over rough ground.',
        ),
        VetTreatmentStep(
          phase: 'Days 3–5',
          title: 'Daily Antiseptic Dressing & Hoof Bath',
          details:
              'Flush interdigital space with warm 5% Copper Sulphate wash, dry gently, and apply antiseptic cream twice daily.',
        ),
        VetTreatmentStep(
          phase: 'Days 6–7',
          title: 'Recovery Check & Chat Follow-Up',
          details:
              'Record a 15-second walking video and upload in Farmer Chat for doctor clearance before full herd grazing.',
        ),
      ];
      withdrawal =
          'Milk Withdrawal: 72 hrs after final antibiotic dose • Meat Withdrawal: 14 days';
    } else if (condLower.contains('bloat') || condLower.contains('tympany')) {
      meds = const [
        VetMedicationItem(
          name: 'Anti-Bloat Simethicone Emulsion',
          dosage: '50 ml orally stat, repeat at 6 hrs',
          duration: '2 days',
          iconTone: 'blue',
          instructions: 'Drench slowly with head level to prevent aspiration',
        ),
        VetMedicationItem(
          name: 'Rumenotoric & Digestant Powder',
          dosage: '25 gm twice daily',
          duration: '5 days',
          iconTone: 'amber',
          instructions: 'Mix with jaggery or lukewarm water',
        ),
        VetMedicationItem(
          name: 'Mineral Mixture',
          dosage: '50 gm daily',
          duration: '30 days',
          iconTone: 'red',
          instructions: 'Resume once ruminal motility stabilizes',
        ),
        VetMedicationItem(
          name: 'Probiotic Yeast Bolus',
          dosage: '1 bolus twice daily',
          duration: '5 days',
          iconTone: 'green',
          instructions: 'Restores healthy rumen microflora',
        ),
      ];
      clinicalNotes = const [
        'Withhold lush wet legume fodder for 24 hours; feed dry straw only.',
        'Keep front quarters slightly elevated and monitor left flank every 2 hours.',
      ];
      planSteps = const [
        VetTreatmentStep(
          phase: 'Hours 0–6',
          title: 'Immediate Gas Relief & Anti-Foaming',
          details:
              'Administer anti-bloat drench immediately. Walk animal gently uphill; call 1962 immediately if severe breathing distress occurs.',
        ),
        VetTreatmentStep(
          phase: 'Days 2–3',
          title: 'Rumen Motility Restoration',
          details:
              'Provide dry hay, clean drinking water, and rumenotoric powder twice daily until cud chewing normalizes.',
        ),
        VetTreatmentStep(
          phase: 'Days 4–7',
          title: 'Preventive Ration Calibration',
          details:
              'Reintroduce wilted green fodder gradually (always after dry roughage) and share recovery update in chat.',
        ),
      ];
      withdrawal = 'No milk withdrawal required for oral anti-bloat & probiotic therapy';
    } else {
      // Default LSD / Skin & General Clinical Prescription matching reference design
      meds = const [
        VetMedicationItem(
          name: 'Tab. Oxytetracycline',
          dosage: '1 tablet twice daily',
          duration: '5 days',
          iconTone: 'blue',
          instructions: 'Complete full 5-day course to prevent secondary infection',
        ),
        VetMedicationItem(
          name: 'Multivitamin Syrup',
          dosage: '10 ml once daily',
          duration: '7 days',
          iconTone: 'amber',
          instructions: 'Supports immunity and appetite recovery',
        ),
        VetMedicationItem(
          name: 'Mineral Mixture',
          dosage: '50 gm daily',
          duration: '30 days',
          iconTone: 'red',
          instructions: 'Mix daily with concentrate ration for coat & milk recovery',
        ),
        VetMedicationItem(
          name: 'Apply Antiseptic Cream',
          dosage: 'Twice daily',
          duration: '7 days',
          iconTone: 'amber',
          instructions: 'Apply gently over cleaned cutaneous nodules/lesions',
        ),
      ];
      clinicalNotes = const [
        'Maintain hygiene and clean shelter. Monitor for 7 days and share photos.',
      ];
      planSteps = const [
        VetTreatmentStep(
          phase: 'Days 1–2',
          title: 'Quarantine & Vector Control',
          details:
              'Isolate animal from healthy herd in a clean, fly-protected shed. Ensure plenty of fresh water and soft palatable feed.',
        ),
        VetTreatmentStep(
          phase: 'Days 3–5',
          title: 'Active Antimicrobial & Lesion Care',
          details:
              'Continue Tab. Oxytetracycline & Multivitamin Syrup strictly on schedule; clean lesions daily and apply antiseptic cream.',
        ),
        VetTreatmentStep(
          phase: 'Days 6–7',
          title: 'Photo Verification & Mineral Support',
          details:
              'Upload follow-up lesion photos in Farmer Chat after 7 days to confirm scab healing and continue Mineral Mixture for 30 days.',
        ),
      ];
      withdrawal =
          'Milk Withdrawal: 72 hrs after final antibiotic dose • Meat Withdrawal: 14 days';
    }

    return VetPrescription(
      id: rxNumber,
      caseId: caseData.id,
      doctorId: doctorId,
      doctorName: doctorName,
      animalName: caseData.animalName,
      animalSpecies: caseData.species,
      animalTag: caseData.tag,
      farmerName: caseData.location.farmerName,
      condition: caseData.possibleCondition,
      medications: meds,
      notes: clinicalNotes,
      treatmentSteps: planSteps,
      withdrawalAdvisory: withdrawal,
      createdAt: DateTime.now(),
    );
  }
}
