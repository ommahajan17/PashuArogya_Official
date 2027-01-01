enum ActivityType { vaccine, deworming, milk, calving, health, ai, vetRecord }

class AnimalActivity {
  final String title;
  final String date;
  final String status;
  final ActivityType type;

  const AnimalActivity({
    required this.title,
    required this.date,
    required this.status,
    required this.type,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'date': date,
    'status': status,
    'type': type.name,
  };

  factory AnimalActivity.fromMap(Map<String, dynamic> map) => AnimalActivity(
    title: map['title'] ?? '',
    date: map['date'] ?? '',
    status: map['status'] ?? '',
    type: ActivityType.values.firstWhere(
      (e) => e.name == map['type'],
      orElse: () => ActivityType.health,
    ),
  );
  AnimalActivity copyWith({
    String? title,
    String? date,
    String? status,
    ActivityType? type,
  }) => AnimalActivity(
    title: title ?? this.title,
    date: date ?? this.date,
    status: status ?? this.status,
    type: type ?? this.type,
  );
}

class VetHealthRecord {
  final String id;
  final String doctorName;
  final String? doctorRegNo;
  final String? clinicOrHospital;
  final String date;
  final String diagnosis;
  final String symptoms;
  final String treatment;
  final String? followUpDate;
  final String? notes;
  final bool isVerifiedByVet;

  const VetHealthRecord({
    required this.id,
    required this.doctorName,
    this.doctorRegNo,
    this.clinicOrHospital,
    required this.date,
    required this.diagnosis,
    required this.symptoms,
    required this.treatment,
    this.followUpDate,
    this.notes,
    this.isVerifiedByVet = true,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'doctorName': doctorName,
    'doctorRegNo': doctorRegNo,
    'clinicOrHospital': clinicOrHospital,
    'date': date,
    'diagnosis': diagnosis,
    'symptoms': symptoms,
    'treatment': treatment,
    'followUpDate': followUpDate,
    'notes': notes,
    'isVerifiedByVet': isVerifiedByVet,
  };

  factory VetHealthRecord.fromMap(Map<String, dynamic> map) => VetHealthRecord(
    id: map['id'] ?? 'VR-${DateTime.now().millisecondsSinceEpoch}',
    doctorName: map['doctorName'] ?? '',
    doctorRegNo: map['doctorRegNo'],
    clinicOrHospital: map['clinicOrHospital'],
    date: map['date'] ?? '',
    diagnosis: map['diagnosis'] ?? '',
    symptoms: map['symptoms'] ?? '',
    treatment: map['treatment'] ?? '',
    followUpDate: map['followUpDate'],
    notes: map['notes'],
    isVerifiedByVet: map['isVerifiedByVet'] ?? true,
  );

  VetHealthRecord copyWith({
    String? id,
    String? doctorName,
    String? doctorRegNo,
    String? clinicOrHospital,
    String? date,
    String? diagnosis,
    String? symptoms,
    String? treatment,
    String? followUpDate,
    String? notes,
    bool? isVerifiedByVet,
  }) => VetHealthRecord(
    id: id ?? this.id,
    doctorName: doctorName ?? this.doctorName,
    doctorRegNo: doctorRegNo ?? this.doctorRegNo,
    clinicOrHospital: clinicOrHospital ?? this.clinicOrHospital,
    date: date ?? this.date,
    diagnosis: diagnosis ?? this.diagnosis,
    symptoms: symptoms ?? this.symptoms,
    treatment: treatment ?? this.treatment,
    followUpDate: followUpDate ?? this.followUpDate,
    notes: notes ?? this.notes,
    isVerifiedByVet: isVerifiedByVet ?? this.isVerifiedByVet,
  );
}

class Animal {
  Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.age,
    this.backendId,
    this.dateOfBirth,
    this.color,
    this.weightKg,
    this.gender = 'Female',
    this.breed = 'Desi / Cross',
    this.tagNumber,
    this.status = 'Healthy',
    this.photoUrl = 'assets/images/dashboard_reference.png',
    String? lastVaccine,
    String? lastDeworming,
    double? dailyMilk,
    int? calvingCount,
    String? calvesRecords,
    String? lactationStage,
    String? pregnancyStatus,
    String? notes,
    List<AnimalActivity>? activities,
    List<VetHealthRecord>? vetRecords,
    String? healthPassportCode,
    // ignore: prefer_initializing_formals
  }) : _lastVaccine = lastVaccine,
       // ignore: prefer_initializing_formals
       _lastDeworming = lastDeworming,
       _dailyMilk = dailyMilk ?? 0.0,
       _calvingCount = calvingCount ?? 0,
       _calvesRecords = calvesRecords ?? 'No calves recorded',
       _lactationStage = lactationStage ?? 'Milking',
       _pregnancyStatus = pregnancyStatus ?? 'Non-Pregnant',
       _notes = notes ?? '',
       _activities = activities ?? const [],
       _vetRecords = vetRecords ?? const [],
       healthPassportCode =
           healthPassportCode ?? 'HP-${id.replaceAll('-', '')}';

  final String id;
  final String? backendId;
  final String name;
  final String species;
  final String age;
  final DateTime? dateOfBirth;
  final String? color;
  final double? weightKg;
  final String gender;
  final String breed;
  final String? tagNumber;
  final String status;
  final String photoUrl;
  final String? _lastVaccine;
  final String? _lastDeworming;
  final double? _dailyMilk;
  final int? _calvingCount;
  final String? _calvesRecords;
  final String? _lactationStage;
  final String? _pregnancyStatus;
  final String? _notes;
  final String healthPassportCode;
  final List<AnimalActivity>? _activities;
  final List<VetHealthRecord>? _vetRecords;

  String get lastVaccine => _lastVaccine ?? 'None recorded';
  String get lastDeworming => _lastDeworming ?? 'None recorded';
  double get dailyMilk => _dailyMilk ?? 0.0;
  int get calvingCount => _calvingCount ?? 0;
  String get calvesRecords => _calvesRecords ?? 'No calves recorded';
  String get lactationStage => _lactationStage ?? 'Milking';
  String get pregnancyStatus => _pregnancyStatus ?? 'Non-Pregnant';
  String get notes => _notes ?? '';
  List<AnimalActivity> get activities => _activities ?? const [];
  List<VetHealthRecord> get vetRecords => _vetRecords ?? const [];

  bool get isHealthy {
    final s = status.toLowerCase().trim();
    if (s.contains('attention') ||
        s.contains('treatment') ||
        s.contains('sick') ||
        s.contains('काळजी') ||
        s.contains('उपचार') ||
        s.contains('बीमार')) {
      return false;
    }

    return s.contains('healthy') ||
        s.contains('active') ||
        s.contains('fit') ||
        s.contains('normal') ||
        s.contains('निरोगी') ||
        s.contains('स्वस्थ');
  }

  Animal copyWith({
    String? id,
    String? backendId,
    String? name,
    String? species,
    String? age,
    DateTime? dateOfBirth,
    String? color,
    double? weightKg,
    String? gender,
    String? breed,
    String? tagNumber,
    String? status,
    String? photoUrl,
    String? lastVaccine,
    String? lastDeworming,
    double? dailyMilk,
    int? calvingCount,
    String? calvesRecords,
    String? lactationStage,
    String? pregnancyStatus,
    String? notes,
    String? healthPassportCode,
    List<AnimalActivity>? activities,
    List<VetHealthRecord>? vetRecords,
  }) {
    return Animal(
      id: id ?? this.id,
      backendId: backendId ?? this.backendId,
      name: name ?? this.name,
      species: species ?? this.species,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      color: color ?? this.color,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      breed: breed ?? this.breed,
      tagNumber: tagNumber ?? this.tagNumber,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      lastVaccine: lastVaccine ?? this.lastVaccine,
      lastDeworming: lastDeworming ?? this.lastDeworming,
      dailyMilk: dailyMilk ?? this.dailyMilk,
      calvingCount: calvingCount ?? this.calvingCount,
      calvesRecords: calvesRecords ?? this.calvesRecords,
      lactationStage: lactationStage ?? this.lactationStage,
      pregnancyStatus: pregnancyStatus ?? this.pregnancyStatus,
      notes: notes ?? this.notes,
      healthPassportCode: healthPassportCode ?? this.healthPassportCode,
      activities: activities ?? List.from(this.activities),
      vetRecords: vetRecords ?? List.from(this.vetRecords),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'animal_code': id,
      'backend_id': backendId,
      'name': name,
      'species': species,
      'age': age,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'color': color,
      'weight_kg': weightKg,
      'gender': gender,
      'breed': breed,
      'tag_number': tagNumber,
      'status': status,
      'photo_url': photoUrl,
      'last_vaccine': lastVaccine,
      'last_deworming': lastDeworming,
      'daily_milk': dailyMilk,
      'calving_count': calvingCount,
      'calves_records': calvesRecords,
      'lactation_stage': lactationStage,
      'pregnancy_status': pregnancyStatus,
      'notes': notes,
      'passport_code': healthPassportCode,
      'activities': activities.map((a) => a.toMap()).toList(),
      'vet_records': vetRecords.map((r) => r.toMap()).toList(),
    };
  }

  factory Animal.fromMap(Map<String, dynamic> map) {
    return Animal(
      id:
          map['animal_code'] ??
          map['id']?.toString() ??
          'PA-${DateTime.now().millisecondsSinceEpoch}',
      backendId: map['backend_id']?.toString(),
      name: map['name'] ?? 'Livestock',
      species: map['species'] ?? 'Cow',
      age: map['age'] ?? '2 years',
      dateOfBirth: map['date_of_birth'] == null
          ? null
          : DateTime.tryParse(map['date_of_birth'].toString()),
      color: map['color']?.toString(),
      weightKg: (map['weight_kg'] as num?)?.toDouble(),
      gender: map['gender'] ?? 'Female',
      breed: map['breed'] ?? 'Desi / Cross',
      tagNumber: map['tag_number'] ?? map['tagNumber'],
      status: map['status'] ?? 'Healthy',
      photoUrl: map['photo_url'] ?? 'assets/images/dashboard_reference.png',
      lastVaccine: map['last_vaccine'],
      lastDeworming: map['last_deworming'],
      dailyMilk: (map['daily_milk'] as num?)?.toDouble() ?? 0.0,
      calvingCount: (map['calving_count'] as num?)?.toInt() ?? 0,
      calvesRecords: map['calves_records'] ?? 'No calves recorded',
      lactationStage: map['lactation_stage'] ?? 'Milking',
      pregnancyStatus: map['pregnancy_status'] ?? 'Non-Pregnant',
      notes: map['notes'] ?? '',
      healthPassportCode: map['passport_code'],
      activities:
          (map['activities'] as List?)
              ?.map(
                (a) =>
                    AnimalActivity.fromMap(Map<String, dynamic>.from(a as Map)),
              )
              .toList() ??
          const [],
      vetRecords:
          (map['vet_records'] as List?)
              ?.map(
                (r) => VetHealthRecord.fromMap(
                  Map<String, dynamic>.from(r as Map),
                ),
              )
              .toList() ??
          const [],
    );
  }

  factory Animal.fromBackendResponse(Map<String, Object?> map) {
    final backendId = map['id'];
    if (backendId is! String || backendId.trim().isEmpty) {
      throw const FormatException('Animal response has no backend ID.');
    }

    final dateValue = map['dateOfBirth'];
    final dateOfBirth = dateValue is String
        ? DateTime.tryParse(dateValue)
        : null;
    if (dateValue != null && dateOfBirth == null) {
      throw const FormatException('Animal response has an invalid birth date.');
    }

    final animalCode = map['animalCode'];
    final status = map['status'];
    final weight = map['weight'];
    return Animal(
      id: animalCode is String && animalCode.trim().isNotEmpty
          ? animalCode
          : backendId,
      backendId: backendId,
      name: map['name'] as String? ?? '',
      species: map['species'] as String? ?? '',
      breed: map['breed'] as String? ?? '',
      age: map['approximateAge'] as String? ?? '',
      dateOfBirth: dateOfBirth,
      color: map['color'] as String?,
      weightKg: weight is num ? weight.toDouble() : null,
      gender: map['sex'] as String? ?? '',
      status: _displayStatus(status as String? ?? ''),
    );
  }

  static String _displayStatus(String status) => switch (status) {
    'ACTIVE' => 'Active',
    'INACTIVE' => 'Inactive',
    'DECEASED' => 'Deceased',
    'TRANSFER_PENDING' => 'Transfer Pending',
    _ => status,
  };
}
