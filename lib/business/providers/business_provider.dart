import 'package:flutter/foundation.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  business_provider.dart
//  Travel Guide App — Business Side
//  Central provider for the business owner's profile, their business
//  listings, and their dual-role context (owner ↔ regular user).
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum BusinessCategory {
  restaurant,
  hotel,
  cafe,
  attraction,
  spa,
  experience,
  other,
}

enum VerificationStatus { unverified, pending, verified, rejected }

enum BusinessPlan { free, starter, professional, enterprise }

// ── Models ────────────────────────────────────────────────────────────────────

class BusinessHours {
  final bool isOpen;
  final String? openTime; // "09:00"
  final String? closeTime; // "22:00"

  const BusinessHours({
    required this.isOpen,
    this.openTime,
    this.closeTime,
  });

  String get label {
    if (!isOpen) return 'Closed';
    return '${openTime ?? '--'} – ${closeTime ?? '--'}';
  }
}

class BusinessLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String country;
  final String? googleMapsUrl;

  const BusinessLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.country,
    this.googleMapsUrl,
  });
}

class BusinessListing {
  final String id;
  final String name;
  final String description;
  final BusinessCategory category;
  final BusinessLocation location;
  final List<String> photoUrls;
  final String coverPhotoUrl;
  final double averageRating;
  final int reviewCount;
  final VerificationStatus verificationStatus;
  final BusinessPlan plan;
  final Map<String, BusinessHours> weeklyHours; // key: "monday" … "sunday"
  final List<String> amenities;
  final String? phone;
  final String? website;
  final String? instagram;
  final bool isActive;
  final DateTime createdAt;

  const BusinessListing({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.location,
    required this.photoUrls,
    required this.coverPhotoUrl,
    required this.averageRating,
    required this.reviewCount,
    required this.verificationStatus,
    required this.plan,
    required this.weeklyHours,
    required this.amenities,
    this.phone,
    this.website,
    this.instagram,
    required this.isActive,
    required this.createdAt,
  });

  BusinessListing copyWith({
    String? name,
    String? description,
    String? phone,
    String? website,
    String? instagram,
    bool? isActive,
    List<String>? photoUrls,
    String? coverPhotoUrl,
    List<String>? amenities,
    Map<String, BusinessHours>? weeklyHours,
  }) {
    return BusinessListing(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category,
      location: location,
      photoUrls: photoUrls ?? this.photoUrls,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      averageRating: averageRating,
      reviewCount: reviewCount,
      verificationStatus: verificationStatus,
      plan: plan,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      amenities: amenities ?? this.amenities,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      instagram: instagram ?? this.instagram,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}

class OwnerProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;
  final String? bio;
  final DateTime joinedAt;
  final int totalBusinesses;
  final bool emailVerified;

  const OwnerProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    this.bio,
    required this.joinedAt,
    required this.totalBusinesses,
    required this.emailVerified,
  });
}

// ── Provider ──────────────────────────────────────────────────────────────────

class BusinessProvider extends ChangeNotifier {
  // ── State ──────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _error;
  bool _isOwnerMode = true; // false = browsing app as regular user

  OwnerProfile? _ownerProfile;
  List<BusinessListing> _listings = [];
  String? _selectedListingId;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isOwnerMode => _isOwnerMode;
  OwnerProfile? get ownerProfile => _ownerProfile;
  List<BusinessListing> get listings => _listings;

  BusinessListing? get selectedListing {
    if (_selectedListingId == null) return _listings.isEmpty ? null : _listings.first;
    try {
      return _listings.firstWhere((l) => l.id == _selectedListingId);
    } catch (_) {
      return _listings.isEmpty ? null : _listings.first;
    }
  }

  bool get hasListings => _listings.isNotEmpty;
  bool get isVerified =>
      selectedListing?.verificationStatus == VerificationStatus.verified;

  int get activeListingsCount =>
      _listings.where((l) => l.isActive).length;

  // ── Public actions ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await loadBusinessData();
  }

  Future<void> loadBusinessData() async {
    _setLoading(true);
    _error = null;
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      _injectMockData();
    } catch (e) {
      _error = 'Failed to load business data.';
      debugPrint('[BusinessProvider] Error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refresh() => loadBusinessData();

  // Mode toggling (owner ↔ regular user)
  void switchToOwnerMode() {
    if (_isOwnerMode) return;
    _isOwnerMode = true;
    notifyListeners();
  }

  void switchToUserMode() {
    if (!_isOwnerMode) return;
    _isOwnerMode = false;
    notifyListeners();
  }

  void toggleMode() {
    _isOwnerMode = !_isOwnerMode;
    notifyListeners();
  }

  // Listing selection
  void selectListing(String id) {
    _selectedListingId = id;
    notifyListeners();
  }

  // Update listing details
  Future<bool> updateListingInfo({
    required String listingId,
    String? name,
    String? description,
    String? phone,
    String? website,
    String? instagram,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final idx = _listings.indexWhere((l) => l.id == listingId);
      if (idx == -1) return false;
      _listings[idx] = _listings[idx].copyWith(
        name: name,
        description: description,
        phone: phone,
        website: website,
        instagram: instagram,
      );
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[BusinessProvider] updateListingInfo error: $e');
      return false;
    }
  }

  Future<bool> toggleListingActive(String listingId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final idx = _listings.indexWhere((l) => l.id == listingId);
      if (idx == -1) return false;
      _listings[idx] =
          _listings[idx].copyWith(isActive: !_listings[idx].isActive);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateWorkingHours(
      String listingId, Map<String, BusinessHours> hours) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      final idx = _listings.indexWhere((l) => l.id == listingId);
      if (idx == -1) return false;
      _listings[idx] = _listings[idx].copyWith(weeklyHours: hours);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  // ── Mock data (replace with your repository/API calls) ────────────────────
  void _injectMockData() {
    _ownerProfile = OwnerProfile(
      id: 'owner_001',
      name: 'Khalid Mansour',
      email: 'khalid@mybusiness.com',
      phone: '+971 50 000 0001',
      avatarUrl: 'https://i.pravatar.cc/150?img=22',
      bio: 'Hospitality entrepreneur with 12+ years in food & tourism.',
      joinedAt: DateTime(2022, 3, 14),
      totalBusinesses: 2,
      emailVerified: true,
    );

    final defaultHours = {
      'monday': const BusinessHours(isOpen: true, openTime: '12:00', closeTime: '23:00'),
      'tuesday': const BusinessHours(isOpen: true, openTime: '12:00', closeTime: '23:00'),
      'wednesday': const BusinessHours(isOpen: true, openTime: '12:00', closeTime: '23:00'),
      'thursday': const BusinessHours(isOpen: true, openTime: '12:00', closeTime: '00:00'),
      'friday': const BusinessHours(isOpen: true, openTime: '12:00', closeTime: '01:00'),
      'saturday': const BusinessHours(isOpen: true, openTime: '11:00', closeTime: '01:00'),
      'sunday': const BusinessHours(isOpen: true, openTime: '11:00', closeTime: '22:00'),
    };

    _listings = [
      BusinessListing(
        id: 'biz_001',
        name: 'Amber Restaurant',
        description:
            'Contemporary Arabic cuisine in the heart of Dubai DIFC. '
            'Award-winning chef, rooftop terrace, and a curated wine cellar.',
        category: BusinessCategory.restaurant,
        location: const BusinessLocation(
          latitude: 25.2096,
          longitude: 55.2743,
          address: 'Gate Village 3, DIFC',
          city: 'Dubai',
          country: 'UAE',
          googleMapsUrl: 'https://maps.google.com/?q=25.2096,55.2743',
        ),
        photoUrls: [
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
          'https://images.unsplash.com/photo-1424847651672-bf20a4b0982b?w=800',
        ],
        coverPhotoUrl:
            'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200',
        averageRating: 4.7,
        reviewCount: 214,
        verificationStatus: VerificationStatus.verified,
        plan: BusinessPlan.professional,
        weeklyHours: defaultHours,
        amenities: [
          'Outdoor Terrace',
          'Private Dining',
          'Valet Parking',
          'Live Music',
          'Halal',
          'Vegetarian Options',
        ],
        phone: '+971 4 000 1111',
        website: 'https://amberrestaurant.ae',
        instagram: '@amberrestaurantdubai',
        isActive: true,
        createdAt: DateTime(2022, 5, 1),
      ),
      BusinessListing(
        id: 'biz_002',
        name: 'Amber Boutique Hotel',
        description:
            'Intimate 22-room boutique hotel inspired by Andalusian design, '
            'located steps from the Dubai Creek. Rooftop pool, concierge, and '
            'complimentary breakfast.',
        category: BusinessCategory.hotel,
        location: const BusinessLocation(
          latitude: 25.2630,
          longitude: 55.3085,
          address: 'Al Seef District, Bur Dubai',
          city: 'Dubai',
          country: 'UAE',
        ),
        photoUrls: [
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
          'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800',
        ],
        coverPhotoUrl:
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1200',
        averageRating: 4.5,
        reviewCount: 88,
        verificationStatus: VerificationStatus.verified,
        plan: BusinessPlan.starter,
        weeklyHours: {
          'monday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'tuesday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'wednesday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'thursday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'friday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'saturday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
          'sunday': const BusinessHours(isOpen: true, openTime: '00:00', closeTime: '23:59'),
        },
        amenities: [
          'Rooftop Pool',
          'Free Breakfast',
          'Free WiFi',
          'Airport Transfer',
          'Concierge',
          'Non-Smoking Rooms',
        ],
        phone: '+971 4 000 2222',
        website: 'https://amberboutiquehotel.ae',
        instagram: '@amberhotel_dubai',
        isActive: true,
        createdAt: DateTime(2023, 1, 20),
      ),
    ];

    notifyListeners();
  }
}