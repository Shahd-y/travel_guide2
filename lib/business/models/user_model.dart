// ══════════════════════════════════════════════════════════════════════════════
//  user_model.dart
//  Travel Guide App
//  Covers BOTH the regular traveler/user AND the business owner role.
//  A single account can hold both roles simultaneously.
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum UserRole {
  traveler,        // regular user browsing/booking
  businessOwner,   // owns at least one business listing
  admin,           // platform admin
}

enum AccountStatus {
  active,
  suspended,
  deactivated,
  banned,
}

enum AuthProvider {
  email,
  google,
  apple,
  facebook,
}

enum PreferredLanguage {
  english,
  arabic,
  french,
  spanish,
  german;

  String get code {
    switch (this) {
      case PreferredLanguage.english: return 'en';
      case PreferredLanguage.arabic:  return 'ar';
      case PreferredLanguage.french:  return 'fr';
      case PreferredLanguage.spanish: return 'es';
      case PreferredLanguage.german:  return 'de';
    }
  }

  String get label {
    switch (this) {
      case PreferredLanguage.english: return 'English';
      case PreferredLanguage.arabic:  return 'العربية';
      case PreferredLanguage.french:  return 'Français';
      case PreferredLanguage.spanish: return 'Español';
      case PreferredLanguage.german:  return 'Deutsch';
    }
  }
}

// ── Notification preferences ──────────────────────────────────────────────────

class NotificationPreferences {
  final bool bookingAlerts;
  final bool reviewAlerts;
  final bool promotions;
  final bool systemAlerts;
  final bool emailSummary;
  final bool smsAlerts;

  const NotificationPreferences({
    this.bookingAlerts = true,
    this.reviewAlerts = true,
    this.promotions = false,
    this.systemAlerts = true,
    this.emailSummary = true,
    this.smsAlerts = false,
  });

  NotificationPreferences copyWith({
    bool? bookingAlerts,
    bool? reviewAlerts,
    bool? promotions,
    bool? systemAlerts,
    bool? emailSummary,
    bool? smsAlerts,
  }) {
    return NotificationPreferences(
      bookingAlerts: bookingAlerts ?? this.bookingAlerts,
      reviewAlerts: reviewAlerts ?? this.reviewAlerts,
      promotions: promotions ?? this.promotions,
      systemAlerts: systemAlerts ?? this.systemAlerts,
      emailSummary: emailSummary ?? this.emailSummary,
      smsAlerts: smsAlerts ?? this.smsAlerts,
    );
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      bookingAlerts: json['booking_alerts'] as bool? ?? true,
      reviewAlerts: json['review_alerts'] as bool? ?? true,
      promotions: json['promotions'] as bool? ?? false,
      systemAlerts: json['system_alerts'] as bool? ?? true,
      emailSummary: json['email_summary'] as bool? ?? true,
      smsAlerts: json['sms_alerts'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'booking_alerts': bookingAlerts,
    'review_alerts': reviewAlerts,
    'promotions': promotions,
    'system_alerts': systemAlerts,
    'email_summary': emailSummary,
    'sms_alerts': smsAlerts,
  };
}

// ── User preferences ──────────────────────────────────────────────────────────

class UserPreferences {
  final PreferredLanguage language;
  final String currency;
  final bool darkMode;
  final bool twoFactorAuth;
  final bool profilePublic;
  final NotificationPreferences notifications;

  const UserPreferences({
    this.language = PreferredLanguage.english,
    this.currency = 'AED',
    this.darkMode = true,
    this.twoFactorAuth = false,
    this.profilePublic = true,
    this.notifications = const NotificationPreferences(),
  });

  UserPreferences copyWith({
    PreferredLanguage? language,
    String? currency,
    bool? darkMode,
    bool? twoFactorAuth,
    bool? profilePublic,
    NotificationPreferences? notifications,
  }) {
    return UserPreferences(
      language: language ?? this.language,
      currency: currency ?? this.currency,
      darkMode: darkMode ?? this.darkMode,
      twoFactorAuth: twoFactorAuth ?? this.twoFactorAuth,
      profilePublic: profilePublic ?? this.profilePublic,
      notifications: notifications ?? this.notifications,
    );
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      language: PreferredLanguage.values.firstWhere(
          (e) => e.code == json['language'],
          orElse: () => PreferredLanguage.english),
      currency: json['currency'] as String? ?? 'AED',
      darkMode: json['dark_mode'] as bool? ?? true,
      twoFactorAuth: json['two_factor_auth'] as bool? ?? false,
      profilePublic: json['profile_public'] as bool? ?? true,
      notifications: json['notifications'] != null
          ? NotificationPreferences.fromJson(
              json['notifications'] as Map<String, dynamic>)
          : const NotificationPreferences(),
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language.code,
    'currency': currency,
    'dark_mode': darkMode,
    'two_factor_auth': twoFactorAuth,
    'profile_public': profilePublic,
    'notifications': notifications.toJson(),
  };
}

// ── Activity stats (read-only, returned from server) ─────────────────────────

class UserStats {
  final int totalBookings;
  final int completedBookings;
  final int cancelledBookings;
  final int totalReviews;
  final int wishlistCount;
  final int countriesVisited;
  final double totalSpent;
  final String currency;

  const UserStats({
    this.totalBookings = 0,
    this.completedBookings = 0,
    this.cancelledBookings = 0,
    this.totalReviews = 0,
    this.wishlistCount = 0,
    this.countriesVisited = 0,
    this.totalSpent = 0,
    this.currency = 'AED',
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalBookings: json['total_bookings'] as int? ?? 0,
      completedBookings: json['completed_bookings'] as int? ?? 0,
      cancelledBookings: json['cancelled_bookings'] as int? ?? 0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      wishlistCount: json['wishlist_count'] as int? ?? 0,
      countriesVisited: json['countries_visited'] as int? ?? 0,
      totalSpent: (json['total_spent'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'AED',
    );
  }

  Map<String, dynamic> toJson() => {
    'total_bookings': totalBookings,
    'completed_bookings': completedBookings,
    'cancelled_bookings': cancelledBookings,
    'total_reviews': totalReviews,
    'wishlist_count': wishlistCount,
    'countries_visited': countriesVisited,
    'total_spent': totalSpent,
    'currency': currency,
  };
}

// ── User model ────────────────────────────────────────────────────────────────

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? coverPhotoUrl;
  final String? bio;
  final String? nationality;
  final String? city;

  // Role & status
  final List<UserRole> roles;
  final AccountStatus status;
  final AuthProvider authProvider;

  // Verification
  final bool emailVerified;
  final bool phoneVerified;

  // Business (only relevant when role includes businessOwner)
  final List<String> businessIds;

  // Preferences
  final UserPreferences preferences;

  // Stats
  final UserStats stats;

  // Timestamps
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.coverPhotoUrl,
    this.bio,
    this.nationality,
    this.city,
    required this.roles,
    this.status = AccountStatus.active,
    this.authProvider = AuthProvider.email,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.businessIds = const [],
    this.preferences = const UserPreferences(),
    this.stats = const UserStats(),
    required this.createdAt,
    this.lastLoginAt,
    this.updatedAt,
  });

  // ── Derived ────────────────────────────────────────────────────────────────

  bool get isBusinessOwner => roles.contains(UserRole.businessOwner);
  bool get isAdmin => roles.contains(UserRole.admin);
  bool get isActive => status == AccountStatus.active;
  bool get isFullyVerified => emailVerified && phoneVerified;
  bool get hasBusiness => businessIds.isNotEmpty;

  String get firstName => name.split(' ').first;
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  // ── copyWith ───────────────────────────────────────────────────────────────

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatarUrl,
    String? coverPhotoUrl,
    String? bio,
    String? nationality,
    String? city,
    List<UserRole>? roles,
    AccountStatus? status,
    bool? emailVerified,
    bool? phoneVerified,
    List<String>? businessIds,
    UserPreferences? preferences,
    UserStats? stats,
    DateTime? lastLoginAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
      bio: bio ?? this.bio,
      nationality: nationality ?? this.nationality,
      city: city ?? this.city,
      roles: roles ?? this.roles,
      status: status ?? this.status,
      authProvider: authProvider,
      emailVerified: emailVerified ?? this.emailVerified,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      businessIds: businessIds ?? this.businessIds,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ── JSON ───────────────────────────────────────────────────────────────────

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      coverPhotoUrl: json['cover_photo_url'] as String?,
      bio: json['bio'] as String?,
      nationality: json['nationality'] as String?,
      city: json['city'] as String?,
      roles: (json['roles'] as List<dynamic>? ?? ['traveler'])
          .map((r) => UserRole.values.firstWhere(
              (e) => e.name == r, orElse: () => UserRole.traveler))
          .toList(),
      status: AccountStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => AccountStatus.active),
      authProvider: AuthProvider.values.firstWhere(
          (e) => e.name == json['auth_provider'],
          orElse: () => AuthProvider.email),
      emailVerified: json['email_verified'] as bool? ?? false,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      businessIds: List<String>.from(json['business_ids'] as List? ?? []),
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>)
          : const UserPreferences(),
      stats: json['stats'] != null
          ? UserStats.fromJson(json['stats'] as Map<String, dynamic>)
          : const UserStats(),
      createdAt: DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.tryParse(json['last_login_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'avatar_url': avatarUrl,
    'cover_photo_url': coverPhotoUrl,
    'bio': bio,
    'nationality': nationality,
    'city': city,
    'roles': roles.map((r) => r.name).toList(),
    'status': status.name,
    'auth_provider': authProvider.name,
    'email_verified': emailVerified,
    'phone_verified': phoneVerified,
    'business_ids': businessIds,
    'preferences': preferences.toJson(),
    'stats': stats.toJson(),
    'created_at': createdAt.toIso8601String(),
    'last_login_at': lastLoginAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserModel && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'UserModel($id, $name, ${roles.map((r) => r.name).join(', ')})';
}