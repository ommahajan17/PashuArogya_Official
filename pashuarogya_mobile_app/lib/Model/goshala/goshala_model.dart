class Goshala {
  final String id;
  final String name;
  final String location;
  final String city;
  final String distance;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String status; // 'Shelter Available', 'Limited Capacity', 'Available'
  final bool isAvailable;
  final int shelterCapacity;
  final int availableSlots;
  final String phone;
  final String imageUrl;
  final String bannerUrl;
  final List<String> services;
  final String about;
  final Map<String, String> facilities;
  final List<String> photos;
  bool isFavorite;

  Goshala({
    required this.id,
    required this.name,
    required this.location,
    required this.city,
    required this.distance,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.status,
    required this.isAvailable,
    required this.shelterCapacity,
    required this.availableSlots,
    required this.phone,
    required this.imageUrl,
    required this.bannerUrl,
    required this.services,
    required this.about,
    required this.facilities,
    required this.photos,
    this.isFavorite = false,
  });

  Goshala copyWith({
    String? id,
    String? name,
    String? location,
    String? city,
    String? distance,
    double? distanceKm,
    double? rating,
    int? reviewCount,
    String? status,
    bool? isAvailable,
    int? shelterCapacity,
    int? availableSlots,
    String? phone,
    String? imageUrl,
    String? bannerUrl,
    List<String>? services,
    String? about,
    Map<String, String>? facilities,
    List<String>? photos,
    bool? isFavorite,
  }) {
    return Goshala(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      city: city ?? this.city,
      distance: distance ?? this.distance,
      distanceKm: distanceKm ?? this.distanceKm,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      status: status ?? this.status,
      isAvailable: isAvailable ?? this.isAvailable,
      shelterCapacity: shelterCapacity ?? this.shelterCapacity,
      availableSlots: availableSlots ?? this.availableSlots,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      services: services ?? this.services,
      about: about ?? this.about,
      facilities: facilities ?? this.facilities,
      photos: photos ?? this.photos,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class ShelterRequestRecord {
  final String id;
  final String goshalaId;
  final String goshalaName;
  final String animalName;
  final String animalDetails;
  final String reasonTitle;
  final String reasonSubtitle;
  final String location;
  final String additionalNotes;
  final List<String> photoPaths;
  final DateTime createdAt;
  final String status;

  const ShelterRequestRecord({
    required this.id,
    required this.goshalaId,
    required this.goshalaName,
    required this.animalName,
    required this.animalDetails,
    required this.reasonTitle,
    required this.reasonSubtitle,
    required this.location,
    required this.additionalNotes,
    required this.photoPaths,
    required this.createdAt,
    this.status = 'Under Review',
  });
}

class GoshalaData {
  static List<Goshala> getGoshalas() {
    return [
      Goshala(
        id: 'GOSH-001',
        name: 'Shree Gau Seva Goshala',
        location: 'Pune, Maharashtra • 2 km',
        city: 'Pune',
        distance: '2 km',
        distanceKm: 2.0,
        rating: 4.8,
        reviewCount: 120,
        status: 'Shelter Available',
        isAvailable: true,
        shelterCapacity: 150,
        availableSlots: 28,
        phone: '+91 98221 44556',
        imageUrl: 'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=400&q=80',
        bannerUrl: 'https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=1200&q=80',
        services: [
          'Shelter Support',
          'Veterinary Care',
          'Food & Nutrition',
          'Adoption Programs',
        ],
        about:
            'A trusted goshala providing temporary and long-term shelter, veterinary care and proper nutrition for cattle.',
        facilities: {
          'Shelter Capacity': '150 animals',
          'Veterinary Care': 'Available',
          'Food & Nutrition': 'Available',
          'Adoption Program': 'Available',
        },
        photos: [
          'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=600&q=80',
          'https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=600&q=80',
          'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=600&q=80',
        ],
        isFavorite: false,
      ),
      Goshala(
        id: 'GOSH-002',
        name: 'Krishna Goshala',
        location: 'Haveli, Pune • 8 km',
        city: 'Haveli',
        distance: '8 km',
        distanceKm: 8.0,
        rating: 4.5,
        reviewCount: 90,
        status: 'Limited Capacity',
        isAvailable: false,
        shelterCapacity: 80,
        availableSlots: 4,
        phone: '+91 98224 77889',
        imageUrl: 'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=400&q=80',
        bannerUrl: 'https://images.unsplash.com/photo-1527153857715-3908f2bae5e8?auto=format&fit=crop&w=1200&q=80',
        services: [
          'Shelter Support',
          'Emergency Care',
          'Fodder Bank',
          'Elderly Cattle Care',
        ],
        about:
            'Dedicated community goshala focusing on senior, non-milking cows and emergency injury rehabilitation.',
        facilities: {
          'Shelter Capacity': '80 animals',
          'Veterinary Care': 'On-Call',
          'Food & Nutrition': 'Available',
          'Adoption Program': 'Limited',
        },
        photos: [
          'https://images.unsplash.com/photo-1570042225831-d98fa7577f1e?auto=format&fit=crop&w=600&q=80',
        ],
        isFavorite: false,
      ),
      Goshala(
        id: 'GOSH-003',
        name: 'Sanatan Goshala',
        location: 'Wagholi, Pune • 12 km',
        city: 'Wagholi',
        distance: '12 km',
        distanceKm: 12.0,
        rating: 4.3,
        reviewCount: 60,
        status: 'Available',
        isAvailable: true,
        shelterCapacity: 200,
        availableSlots: 45,
        phone: '+91 98229 11334',
        imageUrl: 'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&w=400&q=80',
        bannerUrl: 'https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=1200&q=80',
        services: [
          'Shelter Support',
          'Veterinary Care',
          'Organic Grazing',
          'Adoption Programs',
        ],
        about:
            'Large-scale sanctuary offering open-range grazing, round-the-clock doctor care, and indigenous Gir cow conservation.',
        facilities: {
          'Shelter Capacity': '200 animals',
          'Veterinary Care': 'Available',
          'Food & Nutrition': 'Available',
          'Adoption Program': 'Available',
        },
        photos: [
          'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&w=600&q=80',
        ],
        isFavorite: false,
      ),
      Goshala(
        id: 'GOSH-004',
        name: 'Jeev Dayaa Goshala',
        location: 'Saswad, Pune • 15 km',
        city: 'Saswad',
        distance: '15 km',
        distanceKm: 15.0,
        rating: 4.2,
        reviewCount: 45,
        status: 'Available',
        isAvailable: true,
        shelterCapacity: 110,
        availableSlots: 18,
        phone: '+91 98222 33445',
        imageUrl: 'https://images.unsplash.com/photo-1527153857715-3908f2bae5e8?auto=format&fit=crop&w=400&q=80',
        bannerUrl: 'https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=1200&q=80',
        services: [
          'Shelter Support',
          'Veterinary Care',
          'Food & Nutrition',
          'Disaster Relocation',
        ],
        about:
            'Non-profit charitable shelter dedicated to rescue animals, abandoned cattle, and medical recuperation.',
        facilities: {
          'Shelter Capacity': '110 animals',
          'Veterinary Care': 'Available',
          'Food & Nutrition': 'Available',
          'Adoption Program': 'Available',
        },
        photos: [
          'https://images.unsplash.com/photo-1527153857715-3908f2bae5e8?auto=format&fit=crop&w=600&q=80',
        ],
        isFavorite: false,
      ),
    ];
  }
}
