import 'package:flutter/foundation.dart';

import '../app/app_state.dart';

class VetReview {
  const VetReview({
    required this.id,
    required this.farmerName,
    required this.farmerLocation,
    required this.rating,
    required this.date,
    required this.animalType,
    required this.treatment,
    required this.comment,
    this.verified = true,
    this.likesCount = 0,
  });

  final String id;
  final String farmerName;
  final String farmerLocation;
  final double rating;
  final String date;
  final String animalType;
  final String treatment;
  final String comment;
  final bool verified;
  final int likesCount;

  VetReview copyWith({
    String? id,
    String? farmerName,
    String? farmerLocation,
    double? rating,
    String? date,
    String? animalType,
    String? treatment,
    String? comment,
    bool? verified,
    int? likesCount,
  }) {
    return VetReview(
      id: id ?? this.id,
      farmerName: farmerName ?? this.farmerName,
      farmerLocation: farmerLocation ?? this.farmerLocation,
      rating: rating ?? this.rating,
      date: date ?? this.date,
      animalType: animalType ?? this.animalType,
      treatment: treatment ?? this.treatment,
      comment: comment ?? this.comment,
      verified: verified ?? this.verified,
      likesCount: likesCount ?? this.likesCount,
    );
  }
}

class VetClinicInfo {
  const VetClinicInfo({
    required this.name,
    required this.marathiName,
    required this.hospitalType,
    required this.address,
    required this.landmark,
    required this.timings,
    required this.emergencyAvailable,
    required this.emergencyContact,
    required this.landlineContact,
    required this.facilities,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.travelEstimate,
  });

  final String name;
  final String marathiName;
  final String hospitalType;
  final String address;
  final String landmark;
  final String timings;
  final bool emergencyAvailable;
  final String emergencyContact;
  final String landlineContact;
  final List<String> facilities;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final String travelEstimate;
}

class VetDoctor {
  VetDoctor({
    required this.id,
    required this.name,
    required this.marathiName,
    required this.qualification,
    required this.specialization,
    required this.experienceYears,
    required this.registrationNumber,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.fee,
    required this.isAvailable,
    required this.phone,
    required this.email,
    required this.tags,
    required this.about,
    required this.clinic,
    required this.reviews,
    required this.ratingDistribution,
  });

  final String id;
  final String name;
  final String marathiName;
  final String qualification;
  final String specialization;
  final int experienceYears;
  final String registrationNumber;
  double rating;
  int reviewCount;
  final double distanceKm;
  final int fee;
  final bool isAvailable;
  final String phone;
  final String email;
  final List<String> tags;
  final String about;
  final VetClinicInfo clinic;
  final List<VetReview> reviews;
  final Map<int, int> ratingDistribution;

  factory VetDoctor.fromBackend(Map<String, Object?> row) {
    final id = row['veterinarian_id']?.toString() ?? '';
    final name = row['full_name']?.toString().trim();
    final qualification = row['qualification']?.toString().trim();
    final specialization = row['specialization']?.toString().trim();
    final regNo = row['registration_number']?.toString().trim();
    final phone = row['phone']?.toString().trim() ?? '';
    final email = row['email']?.toString().trim() ?? '';
    final serviceArea = row['service_area']?.toString().trim();
    final availability = row['availability_status']?.toString().toUpperCase();
    final lat = (row['latitude'] as num?)?.toDouble() ?? 0.0;
    final lng = (row['longitude'] as num?)?.toDouble() ?? 0.0;
    final experience = (row['experience_years'] as num?)?.toInt() ?? 0;
    final distanceMeters = (row['distance_meters'] as num?)?.toDouble() ?? 0.0;
    final distanceKm = distanceMeters / 1000.0;
    final consultationMode = row['consultation_mode']?.toString().trim();
    final displayName = name?.isNotEmpty == true ? name! : 'Veterinarian';
    final displaySpecialization = specialization?.isNotEmpty == true
        ? specialization!
        : 'General veterinary';
    final displayQualification = qualification?.isNotEmpty == true
        ? qualification!
        : 'Not provided';
    final displayArea = serviceArea?.isNotEmpty == true
        ? serviceArea!
        : 'Location unavailable';

    return VetDoctor(
      id: id,
      name: displayName,
      marathiName: displayName,
      qualification: displayQualification,
      specialization: displaySpecialization,
      experienceYears: experience,
      registrationNumber: regNo?.isNotEmpty == true ? regNo! : 'Not provided',
      rating: 0,
      reviewCount: 0,
      distanceKm: distanceKm,
      fee: 0,
      isAvailable: availability == null || availability == 'AVAILABLE',
      phone: phone,
      email: email,
      tags: [
        displaySpecialization,
        if (consultationMode?.isNotEmpty == true) consultationMode!,
      ],
      about: 'Verified veterinarian profile loaded from the service.',
      clinic: VetClinicInfo(
        name: displayArea,
        marathiName: displayArea,
        hospitalType: displaySpecialization,
        address: displayArea,
        landmark: 'Not provided',
        timings: availability == 'AVAILABLE' ? 'Available now' : 'Check availability',
        emergencyAvailable: false,
        emergencyContact: phone.isNotEmpty ? phone : 'Not provided',
        landlineContact: phone.isNotEmpty ? phone : 'Not provided',
        facilities: const [],
        latitude: lat,
        longitude: lng,
        distanceKm: distanceKm,
        travelEstimate: distanceKm > 0
            ? '${distanceKm.toStringAsFixed(1)} km away'
            : 'Nearby',
      ),
      reviews: const [],
      ratingDistribution: const {},
    );
  }

  void addReview(VetReview newReview) {
    reviews.insert(0, newReview);
    reviewCount += 1;
    final starKey = newReview.rating.round().clamp(1, 5);
    ratingDistribution[starKey] = (ratingDistribution[starKey] ?? 0) + 1;
    // Recalculate average
    double totalStars = 0;
    int totalCount = 0;
    ratingDistribution.forEach((stars, count) {
      totalStars += stars * count;
      totalCount += count;
    });
    if (totalCount > 0) {
      rating = double.parse((totalStars / totalCount).toStringAsFixed(1));
    }
  }
}

class VetDoctorRegistry extends ChangeNotifier {
  VetDoctorRegistry._internal() {
    _initDoctors();
  }
  static final VetDoctorRegistry instance = VetDoctorRegistry._internal();

  late List<VetDoctor> _doctors;
  List<VetDoctor> get doctors => List.unmodifiable(_doctors);

  void _initDoctors() {
    _doctors = [
      VetDoctor(
        id: 'VET-1029',
        name: 'Dr. Priya Sharma',
        marathiName: 'डॉ. प्रिया शर्मा',
        qualification: 'B.V.Sc & A.H',
        specialization: 'Livestock Medicine & Dairy Health',
        experienceYears: 8,
        registrationNumber: 'VCI/MH-84920',
        rating: 4.8,
        reviewCount: 124,
        distanceKm: 2.0,
        fee: 300,
        isAvailable: true,
        phone: '+91 98220 14590',
        email: 'dr.priya.vet@pashuarogya.gov.in',
        tags: const [
          'Cattle Specialist',
          'Bovine Surgery',
          'Vaccination',
          'Dairy Nutrition',
        ],
        about: 'Experienced veterinary surgeon specializing in dairy cattle health, bovine clinical medicine, mastitis management, and emergency livestock trauma care. Has successfully treated over 4,500 dairy cows and buffaloes across Khed taluka.',
        clinic: const VetClinicInfo(
          name: 'Pashu Sanjeevani Veterinary Polyclinic & Hospital',
          marathiName: 'पशु संजीवनी पशुवैद्यकीय दवाखाना व रुग्णालय',
          hospitalType:
              'Government Recognized Veterinary Hospital & Diagnostic Center',
          address: 'Shop No. 4-6, APMC Kisan Market Road, Opp. Taluka Dudh Sangh, Khed (Rajgurunagar), Pune - 410505',
          landmark:
              'Beside Government Milk Chilling Center & Livestock Mandi Gate 2',
          timings: 'Mon - Sat: 8:00 AM - 8:30 PM | Sunday: 9:00 AM - 2:00 PM',
          emergencyAvailable: true,
          emergencyContact: '+91 98220 14590',
          landlineContact: '02135-245890',
          facilities: [
            'Ultrasound & Sonography (गर्भावस्था तपासणी)',
            'Digital X-Ray for Livestock (हाडांचे एक्स-रे)',
            'Minor Surgery OT (शस्त्रक्रिया कक्ष)',
            'Vaccine Cold Storage (-20°C)',
            'Livestock Ambulance Van (पशु रुग्णवाहिका)',
            'Pathology & Milk Testing Lab (दूध व रक्त तपासणी)',
          ],
          latitude: 18.8540,
          longitude: 73.9160,
          distanceKm: 2.0,
          travelEstimate: '6-8 mins by vehicle / tractor',
        ),
        ratingDistribution: {5: 98, 4: 18, 3: 5, 2: 2, 1: 1},
        reviews: [
          const VetReview(
            id: 'REV-101',
            farmerName: 'Tukaram B. Patil',
            farmerLocation: 'Khed (Wafgaon)',
            rating: 5.0,
            date: '2 days ago',
            animalType: 'HF Cross Cow (3 yrs)',
            treatment: 'Acute Mastitis & High Fever Saline',
            comment: 'Dr. Priya visited my farm within 25 minutes of calling. She gave the right injection and milk fever calcium bottle. My cow stood up within 3 hours and is eating green fodder properly now. Fees are very fair.',
            verified: true,
            likesCount: 14,
          ),
          const VetReview(
            id: 'REV-102',
            farmerName: 'Sopanrao M. Shinde',
            farmerLocation: 'Chakan Village',
            rating: 5.0,
            date: '1 week ago',
            animalType: 'Murrah Buffalo (4 yrs)',
            treatment: 'Difficult Calving (Dystocia) Assisted Delivery',
            comment: 'Midnight emergency delivery was handled with supreme skill. Both mother buffalo and newborn calf are healthy and playful. Highly recommended doctor for dairy farmers in Pune rural!',
            verified: true,
            likesCount: 22,
          ),
          const VetReview(
            id: 'REV-103',
            farmerName: 'Ganesh V. Jagtap',
            farmerLocation: 'Manchar',
            rating: 4.5,
            date: '2 weeks ago',
            animalType: 'Gir Heifer (2 yrs)',
            treatment: 'Deworming & Mineral Deficiency Diet Plan',
            comment: 'Dr. Priya reviewed our WhatsApp chat photos and diet mixture. Suggested Chelated Mineral Mixture and Albendazole suspension. Weight and coat shine improved noticeably in 15 days.',
            verified: true,
            likesCount: 9,
          ),
          const VetReview(
            id: 'REV-104',
            farmerName: 'Babanrao K. Gawade',
            farmerLocation: 'Shirur Taluka',
            rating: 5.0,
            date: '1 month ago',
            animalType: 'Jersey Cow (5 yrs)',
            treatment: 'Foot Rot (Interdigital Necrobacillosis)',
            comment: 'Proper hoof trimming, antiseptic copper sulphate bandaging, and antibiotic course completely cured severe lameness. Very polite and patient doctor.',
            verified: true,
            likesCount: 17,
          ),
        ],
      ),
      VetDoctor(
        id: 'VET-2044',
        name: 'Dr. Amit Kulkarni',
        marathiName: 'डॉ. अमित कुलकर्णी',
        qualification: 'M.V.Sc (Veterinary Medicine)',
        specialization: 'Herd Epidemiology & Reproductive Health',
        experienceYears: 12,
        registrationNumber: 'VCI/MH-62118',
        rating: 4.8,
        reviewCount: 96,
        distanceKm: 5.0,
        fee: 350,
        isAvailable: true,
        phone: '+91 94220 88219',
        email: 'dr.amit.vet@pashuarogya.gov.in',
        tags: const ['Large Animals', 'Surgery', 'Nutrition', 'AI Specialist'],
        about: 'Senior veterinary practitioner with 12+ years of field experience in livestock disease prevention, herd epidemiology, and advanced artificial insemination.',
        clinic: const VetClinicInfo(
          name: 'Shree Krishna Veterinary Hospital & Cattle Clinic',
          marathiName: 'श्री कृष्ण पशुवैद्यकीय रुग्णालय',
          hospitalType: 'Specialty Livestock Surgical & Health Hospital',
          address: 'Plot 12, Pune-Nashik Highway Bypass, Near Sugar Factory, Chakan, Pune - 410501',
          landmark: 'Opposite APMC Sub-Yard & Chakan Police Chowki',
          timings: 'Mon - Sun: 7:30 AM - 9:00 PM',
          emergencyAvailable: true,
          emergencyContact: '+91 94220 88219',
          landlineContact: '02135-278190',
          facilities: [
            'Digital Sonography & Pregnancy Ultrasound',
            'Surgical Theater for Large Animals',
            'Semen Cryo-Bank & Liquid Nitrogen Storage',
            'Farm Visit Mobile Medical Unit',
          ],
          latitude: 18.7580,
          longitude: 73.8590,
          distanceKm: 5.0,
          travelEstimate: '12-15 mins by vehicle',
        ),
        ratingDistribution: {5: 80, 4: 12, 3: 3, 2: 1, 1: 0},
        reviews: [
          const VetReview(
            id: 'REV-201',
            farmerName: 'Balasaheb D. Bhosale',
            farmerLocation: 'Chakan',
            rating: 5.0,
            date: '4 days ago',
            animalType: 'Murrah Buffalo',
            treatment: 'Artificial Insemination (Sexed Semen)',
            comment: 'Accurate heat detection timing and successful conception on first attempt. Excellent doctor!',
            verified: true,
            likesCount: 11,
          ),
        ],
      ),
      VetDoctor(
        id: 'VET-3108',
        name: 'Dr. Sunita Deshmukh',
        marathiName: 'डॉ. सुनिता देशमुख',
        qualification: 'B.V.Sc',
        specialization: 'Small Ruminants & Preventive Animal Care',
        experienceYears: 6,
        registrationNumber: 'VCI/MH-91045',
        rating: 4.6,
        reviewCount: 78,
        distanceKm: 8.5,
        fee: 250,
        isAvailable: false,
        phone: '+91 97654 32180',
        email: 'dr.sunita.vet@pashuarogya.gov.in',
        tags: const ['Goat & Sheep', 'Vaccination', 'First Aid'],
        about: 'Rural animal welfare specialist focusing on small ruminants, goat flock management, community vaccination drives, and livestock preventive care.',
        clinic: const VetClinicInfo(
          name: 'Taluka Animal Welfare Dispensary & Mobile Clinic',
          marathiName: 'तालुका पशुसंवर्धन दवाखाना',
          hospitalType: 'Rural Veterinary Dispensary & First Aid Hub',
          address: 'Station Road, Near Gram Panchayat Office, Alandi Devachi, Pune - 412105',
          landmark:
              'Next to Primary Health Center & Village Cooperative Society',
          timings: 'Mon - Fri: 9:00 AM - 5:30 PM | Sat: 9:00 AM - 1:00 PM',
          emergencyAvailable: false,
          emergencyContact: '+91 97654 32180',
          landlineContact: '02135-263400',
          facilities: [
            'Basic Livestock Diagnostic Station',
            'Vaccination Cold Chain Facility',
            'Emergency First Aid Dressing Room',
          ],
          latitude: 18.6750,
          longitude: 73.8960,
          distanceKm: 8.5,
          travelEstimate: '18-20 mins by vehicle',
        ),
        ratingDistribution: {5: 55, 4: 18, 3: 4, 2: 1, 1: 0},
        reviews: [
          const VetReview(
            id: 'REV-301',
            farmerName: 'Vitthal R. More',
            farmerLocation: 'Alandi Rural',
            rating: 5.0,
            date: '3 weeks ago',
            animalType: 'Osmanabadi Goats (Flock of 18)',
            treatment: 'PPR Vaccination & Enterotoxemia Prevention',
            comment: 'Dr. Sunita vaccinated our entire herd safely. Zero adverse reactions. Great community service.',
            verified: true,
            likesCount: 8,
          ),
        ],
      ),
    ];
  }

  VetDoctor? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  VetDoctor getDoctorByName(String name) {
    return _doctors.firstWhere(
      (d) =>
          d.name.toLowerCase().contains(name.toLowerCase()) ||
          name.toLowerCase().contains(d.name.toLowerCase()),
      orElse: () => _doctors.first,
    );
  }

  void submitReview({
    required String doctorId,
    required String farmerName,
    required String farmerLocation,
    required double rating,
    required String animalType,
    required String treatment,
    required String comment,
  }) {
    final doctor = getDoctorById(doctorId);
    if (doctor != null) {
      final newRev = VetReview(
        id: 'REV-${DateTime.now().millisecondsSinceEpoch}',
        farmerName: farmerName.isEmpty
            ? AppLanguage.tr(
                en: 'Farmer (You)',
                mr: 'शेतकरी (आपण)',
                hi: 'किसान (आप)',
              )
            : farmerName,
        farmerLocation: farmerLocation.isEmpty ? 'Local Farm' : farmerLocation,
        rating: rating,
        date: 'Just now',
        animalType: animalType.isEmpty ? 'Livestock' : animalType,
        treatment: treatment.isEmpty ? 'General Consultation' : treatment,
        comment: comment,
        verified: true,
        likesCount: 0,
      );
      doctor.addReview(newRev);
      notifyListeners();
    }
  }
}
