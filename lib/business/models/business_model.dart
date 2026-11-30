// ══════════════════════════════════════════════════════════════════════════════
//  business_model.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum BusinessCategory {
  restaurant,
  hotel,
  cafe,
  attraction,
  spa,
  experience,
  other;

  String get label {
    switch (this) {
      case BusinessCategory.restaurant:
        return 'Restaurant';
      case BusinessCategory.hotel:
        return 'Hotel';
      case BusinessCategory.cafe:
        return 'Café';
      case BusinessCategory.attraction:
        return 'Attraction';
      case BusinessCategory.spa:
        return 'Spa & Wellness';
      case BusinessCategory.experience:
        return 'Experience';
      case BusinessCategory.other:
        return 'Other';
    }
  }

  String get iconName {
    switch (this) {
      case BusinessCategory.restaurant:
        return 'restaurant_rounded';
      case BusinessCategory.hotel:
        return 'hotel_rounded';
      case BusinessCategory.cafe:
        return 'local_cafe_rounded';
      case BusinessCategory.attraction:
        return 'photo_camera_rounded';
      case BusinessCategory.spa:
        return 'spa_rounded';
      case BusinessCategory.experience:
        return 'explore_rounded';
      case BusinessCategory.other:
        return 'store_rounded';
    }
  }
}

enum VerificationStatus {
  unverified,
  pending,
  verified,
  rejected;

  String get label {
    switch (this) {
      case VerificationStatus.unverified:
        return 'Unverified';
      case VerificationStatus.pending:
        return 'Under Review';
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }

  String get colorHex {
    switch (this) {
      case VerificationStatus.unverified:
        return '#8A8FA8';
      case VerificationStatus.pending:
        return '#E8A020';
      case VerificationStatus.verified:
        return '#06D6A0';
      case VerificationStatus.rejected:
        return '#FF6B6B';
    }
  }
}

enum BusinessPlan {
  free,
  starter,
  professional,
  enterprise;

  String get label {
    switch (this) {
      case BusinessPlan.free:
        return 'Free';
      case BusinessPlan.starter:
        return 'Starter';
      case BusinessPlan.professional:
        return 'Professional';
      case BusinessPlan.enterprise:
        return 'Enterprise';
    }
  }

  bool get hasAnalytics =>
      this == BusinessPlan.professional || this == BusinessPlan.enterprise;

  bool get hasPromotions => this != BusinessPlan.free;

  int get maxPhotos {
    switch (this) {
      case BusinessPlan.free:
        return 5;
      case BusinessPlan.starter:
        return 15;
      case BusinessPlan.professional:
        return 50;
      case BusinessPlan.enterprise:
        return 200;
    }
  }
}

// ── Working hours ─────────────────────────────────────────────────────────────

class BusinessHours {
  final bool isOpen;
  final String? openTime; // "09:00"
  final String? closeTime; // "22:00"

  const BusinessHours({required this.isOpen, this.openTime, this.closeTime});

  String get displayLabel {
    if (!isOpen) return 'Closed';
    return '${openTime ?? '--'} – ${closeTime ?? '--'}';
  }

  bool isCurrentlyOpen() {
    if (!isOpen || openTime == null || closeTime == null) return false;
    final now = DateTime.now();
    parts(t) => t.split(':').map(int.parse).toList();
    final op = parts(openTime!);
    final cl = parts(closeTime!);
    final open = TimeOfDay(hour: op[0], minute: op[1]);
    final close = TimeOfDay(hour: cl[0], minute: cl[1]);
    final current = TimeOfDay(hour: now.hour, minute: now.minute);
    int toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
    return toMinutes(current) >= toMinutes(open) &&
        toMinutes(current) <= toMinutes(close);
  }

  factory BusinessHours.fromJson(Map<String, dynamic> json) {
    return BusinessHours(
      isOpen: json['is_open'] as bool? ?? false,
      openTime: json['open_time'] as String?,
      closeTime: json['close_time'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'is_open': isOpen,
    'open_time': openTime,
    'close_time': closeTime,
  };
}

// Dummy TimeOfDay to keep model self-contained without Flutter import
class TimeOfDay {
  final int hour;
  final int minute;
  const TimeOfDay({required this.hour, required this.minute});
}

// ── Location ──────────────────────────────────────────────────────────────────

class BusinessLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String country;
  final String? googleMapsUrl;
  final String? postalCode;

  const BusinessLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.country,
    this.googleMapsUrl,
    this.postalCode,
  });

  String get fullAddress => '$address, $city, $country';

  factory BusinessLocation.fromJson(Map<String, dynamic> json) {
    return BusinessLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      city: json['city'] as String,
      country: json['country'] as String,
      googleMapsUrl: json['google_maps_url'] as String?,
      postalCode: json['postal_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'city': city,
    'country': country,
    'google_maps_url': googleMapsUrl,
    'postal_code': postalCode,
  };
}

// ── Social / contact ──────────────────────────────────────────────────────────

class BusinessContact {
  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? website;
  final String? instagram;
  final String? facebook;
  final String? tripadvisor;

  const BusinessContact({
    this.phone,
    this.whatsapp,
    this.email,
    this.website,
    this.instagram,
    this.facebook,
    this.tripadvisor,
  });

  factory BusinessContact.fromJson(Map<String, dynamic> json) {
    return BusinessContact(
      phone: json['phone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      instagram: json['instagram'] as String?,
      facebook: json['facebook'] as String?,
      tripadvisor: json['tripadvisor'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'whatsapp': whatsapp,
    'email': email,
    'website': website,
    'instagram': instagram,
    'facebook': facebook,
    'tripadvisor': tripadvisor,
  };
}

// ── Business model ─────────────────────────────────────────────────────────────

class BusinessModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String? tagline;
  final BusinessCategory category;
  final VerificationStatus verificationStatus;
  final BusinessPlan plan;
  final BusinessLocation location;
  final BusinessContact contact;
  final List<String> photoUrls;
  final String coverPhotoUrl;
  final List<String> amenities;
  final List<String> cuisineTypes; // for restaurants/cafes
  final Map<String, BusinessHours> weeklyHours; // 'monday' … 'sunday'
  final double averageRating;
  final int reviewCount;
  final int totalBookings;
  final double? minPrice;
  final double? maxPrice;
  final String currency;
  final bool isActive;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BusinessModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    this.tagline,
    required this.category,
    required this.verificationStatus,
    required this.plan,
    required this.location,
    required this.contact,
    required this.photoUrls,
    required this.coverPhotoUrl,
    required this.amenities,
    this.cuisineTypes = const [],
    required this.weeklyHours,
    required this.averageRating,
    required this.reviewCount,
    required this.totalBookings,
    this.minPrice,
    this.maxPrice,
    this.currency = 'AED',
    required this.isActive,
    this.isFeatured = false,
    required this.createdAt,
    this.updatedAt,
  });

  // ── Derived ────────────────────────────────────────────────────────────────

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  bool get isOpenNow {
    final day = _dayKey(DateTime.now().weekday);
    return weeklyHours[day]?.isCurrentlyOpen() ?? false;
  }

  String _dayKey(int weekday) {
    const days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    return days[(weekday - 1).clamp(0, 6)];
  }

  String get priceRange {
    if (minPrice == null && maxPrice == null) return '';
    if (minPrice != null && maxPrice != null) {
      return '$currency ${minPrice!.toStringAsFixed(0)} – ${maxPrice!.toStringAsFixed(0)}';
    }
    return '$currency ${(minPrice ?? maxPrice)!.toStringAsFixed(0)}+';
  }

  // ── copyWith ───────────────────────────────────────────────────────────────

  BusinessModel copyWith({
    String? name,
    String? description,
    String? tagline,
    VerificationStatus? verificationStatus,
    BusinessPlan? plan,
    BusinessContact? contact,
    List<String>? photoUrls,
    String? coverPhotoUrl,
    List<String>? amenities,
    List<String>? cuisineTypes,
    Map<String, BusinessHours>? weeklyHours,
    double? minPrice,
    double? maxPrice,
    bool? isActive,
    bool? isFeatured,
    DateTime? updatedAt,
  }) {
    return BusinessModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      tagline: tagline ?? this.tagline,
      category: category,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      plan: plan ?? this.plan,
      location: location,
      contact: contact ?? this.contact,
      photoUrls: photoUrls ?? this.photoUrls,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      amenities: amenities ?? this.amenities,
      cuisineTypes: cuisineTypes ?? this.cuisineTypes,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      averageRating: averageRating,
      reviewCount: reviewCount,
      totalBookings: totalBookings,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      currency: currency,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ── JSON ───────────────────────────────────────────────────────────────────

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      tagline: json['tagline'] as String?,
      category: BusinessCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => BusinessCategory.other,
      ),
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == json['verification_status'],
        orElse: () => VerificationStatus.unverified,
      ),
      plan: BusinessPlan.values.firstWhere(
        (e) => e.name == json['plan'],
        orElse: () => BusinessPlan.free,
      ),
      location: BusinessLocation.fromJson(
        json['location'] as Map<String, dynamic>,
      ),
      contact: BusinessContact.fromJson(
        json['contact'] as Map<String, dynamic>? ?? {},
      ),
      photoUrls: List<String>.from(json['photo_urls'] as List? ?? []),
      coverPhotoUrl: json['cover_photo_url'] as String? ?? '',
      amenities: List<String>.from(json['amenities'] as List? ?? []),
      cuisineTypes: List<String>.from(json['cuisine_types'] as List? ?? []),
      weeklyHours: (json['weekly_hours'] as Map<String, dynamic>? ?? {}).map(
        (k, v) =>
            MapEntry(k, BusinessHours.fromJson(v as Map<String, dynamic>)),
      ),
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
      reviewCount: json['review_count'] as int? ?? 0,
      totalBookings: json['total_bookings'] as int? ?? 0,
      minPrice: (json['min_price'] as num?)?.toDouble(),
      maxPrice: (json['max_price'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'AED',
      isActive: json['is_active'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'name': name,
    'description': description,
    'tagline': tagline,
    'category': category.name,
    'verification_status': verificationStatus.name,
    'plan': plan.name,
    'location': location.toJson(),
    'contact': contact.toJson(),
    'photo_urls': photoUrls,
    'cover_photo_url': coverPhotoUrl,
    'amenities': amenities,
    'cuisine_types': cuisineTypes,
    'weekly_hours': weeklyHours.map((k, v) => MapEntry(k, v.toJson())),
    'average_rating': averageRating,
    'review_count': reviewCount,
    'total_bookings': totalBookings,
    'min_price': minPrice,
    'max_price': maxPrice,
    'currency': currency,
    'is_active': isActive,
    'is_featured': isFeatured,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is BusinessModel && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BusinessModel($id, $name, $category)';
}
