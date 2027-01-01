import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

import '../app/brand.dart';

/// Represents a farmer's physical farm location and clinical context for
/// veterinary field navigation, case triage, consultation, and scheduled visits.
class FarmerLocation {
  const FarmerLocation({
    required this.farmerName,
    required this.village,
    required this.fullAddress,
    required this.landmark,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.animalSummary,
    this.caseId,
    this.scheduleTime,
    this.visitType,
    this.urgencyLabel,
    this.accentColor = Brand.green,
    this.approachRoad = 'Pune-Nashik Highway (NH60)',
  });

  final String farmerName;
  final String village;
  final String fullAddress;
  final String landmark;
  final String phone;
  final double latitude;
  final double longitude;
  final String animalSummary;
  final String? caseId;
  final String? scheduleTime;
  final String? visitType;
  final String? urgencyLabel;
  final Color accentColor;
  final String approachRoad;

  LatLng get coordinates => LatLng(latitude, longitude);

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(4)}° N, ${longitude.toStringAsFixed(4)}° E';

  FarmerLocation copyWith({
    String? farmerName,
    String? village,
    String? fullAddress,
    String? landmark,
    String? phone,
    double? latitude,
    double? longitude,
    String? animalSummary,
    String? caseId,
    String? scheduleTime,
    String? visitType,
    String? urgencyLabel,
    Color? accentColor,
    String? approachRoad,
  }) {
    return FarmerLocation(
      farmerName: farmerName ?? this.farmerName,
      village: village ?? this.village,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      phone: phone ?? this.phone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      animalSummary: animalSummary ?? this.animalSummary,
      caseId: caseId ?? this.caseId,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      visitType: visitType ?? this.visitType,
      urgencyLabel: urgencyLabel ?? this.urgencyLabel,
      accentColor: accentColor ?? this.accentColor,
      approachRoad: approachRoad ?? this.approachRoad,
    );
  }
}

/// Centralized geographic directory for the veterinary clinic base and rural
/// farm coordinates across Khed, Chakan, Manchar, Alandi, Rajgurunagar & Shirur.
class FarmerLocationDirectory {
  FarmerLocationDirectory._();

  /// Doctor's default clinic base (Khed / Rajgurunagar Govt. Veterinary Clinic).
  static const LatLng clinicLocation = LatLng(18.8535, 73.8845);
  static const String clinicName = 'Govt. Veterinary Polyclinic, Khed (Pune)';

  static const FarmerLocation sureshMore = FarmerLocation(
    farmerName: 'Suresh More',
    village: 'Chakan, Pune (4.2 km)',
    fullAddress: 'Gat No. 214, More Dairy Farm, Chakan-Talegaon Rd, Tal. Khed, Pune 410501',
    landmark: 'Near Chakan Milk Collection Center & Maruti Mandir',
    phone: '+91 98220 11442',
    latitude: 18.7606,
    longitude: 73.8636,
    animalSummary: 'Murrah Buffalo (5 yrs) • Tag: MH-CHK-8842',
    caseId: 'CASE-1025',
    urgencyLabel: 'CRITICAL EMERGENCY',
    accentColor: Colors.redAccent,
    approachRoad: 'Pune-Nashik Hwy (NH60) → Chakan Chowk',
  );

  static const FarmerLocation ganpatRao = FarmerLocation(
    farmerName: 'Ganpat Rao',
    village: 'Manchar (8.5 km)',
    fullAddress: 'Plot 8, Ambegaon Dairy Belt, Manchar-Bhimashankar Rd, Pune 410503',
    landmark: 'Opposite Manchar Krishi Utpanna Bazar Samiti Gate',
    phone: '+91 98501 22933',
    latitude: 19.0052,
    longitude: 73.9437,
    animalSummary: 'HF Crossbred Cow (4 yrs) • Tag: MH-MNC-3310',
    caseId: 'CASE-1028',
    urgencyLabel: 'CRITICAL EMERGENCY',
    accentColor: Colors.redAccent,
    approachRoad: 'Pune-Nashik Hwy (NH60 North) → Manchar Bypass',
  );

  static const FarmerLocation sunitaShinde = FarmerLocation(
    farmerName: 'Sunita Shinde',
    village: 'Khed (2.1 km)',
    fullAddress: 'Shinde Goat & Livestock Shed, Wada Road, Khed, Pune 410505',
    landmark: 'Beside Khed Zilla Parishad Primary School',
    phone: '+91 97633 44012',
    latitude: 18.8672,
    longitude: 73.8730,
    animalSummary: 'Osmanabadi Goat (2 yrs) • Tag: MH-KHD-9921',
    caseId: 'CASE-1031',
    urgencyLabel: 'EMERGENCY',
    accentColor: Colors.redAccent,
    approachRoad: 'Rajgurunagar-Wada Road (SH54)',
  );

  static const FarmerLocation rajendraPatil = FarmerLocation(
    farmerName: 'Rajendra Patil',
    village: 'Khed (3.5 km)',
    fullAddress: 'Patil Krishi & Dairy Farm, Bhamchandra Road, Khed, Pune 410505',
    landmark: '200m past Bhamchandra Water Tank Phata',
    phone: '+91 99210 55821',
    latitude: 18.8315,
    longitude: 73.9045,
    animalSummary: 'Crossbred HF Cow (3 yrs) • Tag: MH-KHD-4019',
    caseId: 'CASE-1024',
    urgencyLabel: 'MODERATE RISK',
    accentColor: Brand.amber,
    approachRoad: 'Khed-Pabal Link Road → Bhamchandra Phata',
  );

  static const FarmerLocation balasahebThite = FarmerLocation(
    farmerName: 'Balasaheb Thite',
    village: 'Alandi (6.0 km)',
    fullAddress: 'Thite Gir Gaushala & Farm, Alandi-Markal Rd, Tal. Khed, Pune 412105',
    landmark: 'Near Indrayani Bridge & Alandi Markal Phata',
    phone: '+91 94220 88319',
    latitude: 18.6771,
    longitude: 73.8983,
    animalSummary: 'Gir Cow (3 yrs) • Tag: MH-ALN-1028',
    caseId: 'CASE-1029',
    urgencyLabel: 'MODERATE RISK',
    accentColor: Brand.amber,
    approachRoad: 'Chakan-Alandi State Road → Markal Rd',
  );

  static const FarmerLocation vitthalPawar = FarmerLocation(
    farmerName: 'Vitthal Pawar',
    village: 'Rajgurunagar (5.1 km)',
    fullAddress: 'Pawar Agro Farm, Bhima Riverfront Lane, Rajgurunagar, Pune 410505',
    landmark: 'Near Rajgurunagar ST Stand & Bhima Canal',
    phone: '+91 98811 77209',
    latitude: 18.8842,
    longitude: 73.8512,
    animalSummary: 'Sahiwal Heifer (1.5 yrs) • Tag: MH-RJN-7734',
    caseId: 'CASE-1030',
    urgencyLabel: 'ASSIGNED CARE',
    accentColor: Color(0xFF60A5FA),
    approachRoad: 'Rajgurunagar Main Road → Bhima Canal Rd',
  );

  static const FarmerLocation dattatrayJadhav = FarmerLocation(
    farmerName: 'Dattatray Jadhav',
    village: 'Shirur (11.0 km)',
    fullAddress: 'Jadhav Livestock Shed, Shikrapur-Shirur Rd, Tal. Shirur, Pune 412210',
    landmark: 'Adjacent to Shirur Feed Mill & Dairy Cooperative',
    phone: '+91 98902 33118',
    latitude: 18.8273,
    longitude: 74.3746,
    animalSummary: 'Gir Heifer (2 yrs) • Tag: MH-SHR-5021',
    caseId: 'CASE-1026',
    urgencyLabel: 'ROUTINE FOLLOW-UP',
    accentColor: Brand.green,
    approachRoad: 'Chakan-Shikrapur Rd → Pune-Ahilyanagar Hwy',
  );

  static const FarmerLocation rameshPatil = FarmerLocation(
    farmerName: 'Ramesh Patil',
    village: 'Khed (2.4 km)',
    fullAddress: 'Patil Buffalo Farm, Pabal Phata Road, Khed, Pune 410505',
    landmark: 'Behind Khed Sahakari Dudh Sangh',
    phone: '+91 98220 11442',
    latitude: 18.8420,
    longitude: 73.8650,
    animalSummary: 'Murrah Buffalo (Tag: MH-8842)',
    scheduleTime: '09:30 AM',
    visitType: 'In-Clinic Checkup',
    urgencyLabel: 'CONFIRMED',
    accentColor: Brand.forest,
    approachRoad: 'Khed Market Rd → Pabal Phata',
  );

  static const FarmerLocation anitaShinde = FarmerLocation(
    farmerName: 'Anita Shinde',
    village: 'Khed (1.8 km)',
    fullAddress: 'Shinde Goatry Unit, Khed-Alandi Link Lane, Khed, Pune 410505',
    landmark: 'Near Khed Krishi Seva Kendra',
    phone: '+91 97633 44012',
    latitude: 18.8445,
    longitude: 73.8965,
    animalSummary: 'Osmanabadi Goat (Tag: MH-9921)',
    scheduleTime: '04:45 PM',
    visitType: 'Teleconsultation',
    urgencyLabel: 'CONFIRMED',
    accentColor: Color(0xFF2563EB),
    approachRoad: 'Khed-Alandi Link Road',
  );

  static const List<FarmerLocation> all = [];

  /// Returns a location entry populated strictly from caller-supplied fields (no fake directory fallback).
  static FarmerLocation resolve({
    required String farmerName,
    String? village,
    String? phone,
    String? animalSummary,
    String? caseId,
    String? scheduleTime,
    String? visitType,
    Color? accentColor,
  }) {
    return FarmerLocation(
      farmerName: farmerName,
      village: village ?? 'Location not provided',
      fullAddress: village ?? 'Location not provided',
      landmark: 'Not provided',
      phone: phone ?? 'Not provided',
      latitude: 0,
      longitude: 0,
      animalSummary: animalSummary ?? '',
      caseId: caseId,
      scheduleTime: scheduleTime,
      visitType: visitType,
      accentColor: accentColor ?? Brand.green,
      approachRoad: 'Not provided',
    );
  }
}

