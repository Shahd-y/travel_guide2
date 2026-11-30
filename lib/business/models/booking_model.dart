// ══════════════════════════════════════════════════════════════════════════════
//  booking_model.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum BookingStatus {
  pending,
  confirmed,
  declined,
  cancelled,
  completed,
  noShow;

  String get label {
    switch (this) {
      case BookingStatus.pending:    return 'Pending';
      case BookingStatus.confirmed:  return 'Confirmed';
      case BookingStatus.declined:   return 'Declined';
      case BookingStatus.cancelled:  return 'Cancelled';
      case BookingStatus.completed:  return 'Completed';
      case BookingStatus.noShow:     return 'No Show';
    }
  }

  /// Hex color string for UI display
  String get colorHex {
    switch (this) {
      case BookingStatus.pending:    return '#E8A020';
      case BookingStatus.confirmed:  return '#06D6A0';
      case BookingStatus.declined:   return '#FF6B6B';
      case BookingStatus.cancelled:  return '#8A8FA8';
      case BookingStatus.completed:  return '#4A9EFF';
      case BookingStatus.noShow:     return '#BB86FC';
    }
  }

  bool get isActive =>
      this == BookingStatus.pending || this == BookingStatus.confirmed;

  bool get isFinal =>
      this == BookingStatus.completed ||
      this == BookingStatus.declined ||
      this == BookingStatus.cancelled ||
      this == BookingStatus.noShow;
}

enum BookingType {
  restaurant,
  hotel,
  cafe,
  attraction,
  experience;

  String get label {
    switch (this) {
      case BookingType.restaurant: return 'Restaurant';
      case BookingType.hotel:      return 'Hotel';
      case BookingType.cafe:       return 'Café';
      case BookingType.attraction: return 'Attraction';
      case BookingType.experience: return 'Experience';
    }
  }

  String get iconName {
    switch (this) {
      case BookingType.restaurant: return 'restaurant_rounded';
      case BookingType.hotel:      return 'hotel_rounded';
      case BookingType.cafe:       return 'local_cafe_rounded';
      case BookingType.attraction: return 'photo_camera_rounded';
      case BookingType.experience: return 'explore_rounded';
    }
  }
}

enum PaymentStatus { unpaid, paid, refunded, partialRefund }

// ── Guest snapshot ─────────────────────────────────────────────────────────────
// Immutable snapshot of guest details at booking time

class BookingGuest {
  final String userId;
  final String name;
  final String? avatarUrl;
  final String phone;
  final String email;
  final double? guestRating;   // how well they behave as a customer
  final int totalBookings;     // lifetime bookings on the platform

  const BookingGuest({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.phone,
    required this.email,
    this.guestRating,
    this.totalBookings = 0,
  });

  factory BookingGuest.fromJson(Map<String, dynamic> json) {
    return BookingGuest(
      userId: json['user_id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      guestRating: (json['guest_rating'] as num?)?.toDouble(),
      totalBookings: json['total_bookings'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'avatar_url': avatarUrl,
    'phone': phone,
    'email': email,
    'guest_rating': guestRating,
    'total_bookings': totalBookings,
  };
}

// ── Payment info ───────────────────────────────────────────────────────────────

class BookingPayment {
  final PaymentStatus status;
  final double amount;
  final String currency;
  final String? method;       // 'Visa ••••1234', 'Cash', etc.
  final String? transactionId;
  final DateTime? paidAt;

  const BookingPayment({
    required this.status,
    required this.amount,
    required this.currency,
    this.method,
    this.transactionId,
    this.paidAt,
  });

  bool get isPaid => status == PaymentStatus.paid;

  String get formattedAmount => '$currency ${amount.toStringAsFixed(2)}';

  factory BookingPayment.fromJson(Map<String, dynamic> json) {
    return BookingPayment(
      status: PaymentStatus.values.firstWhere(
          (e) => e.name == json['status'], orElse: () => PaymentStatus.unpaid),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'AED',
      method: json['method'] as String?,
      transactionId: json['transaction_id'] as String?,
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status.name,
    'amount': amount,
    'currency': currency,
    'method': method,
    'transaction_id': transactionId,
    'paid_at': paidAt?.toIso8601String(),
  };
}

// ── Booking model ──────────────────────────────────────────────────────────────

class BookingModel {
  final String id;            // e.g. "BK-2048"
  final BookingType type;
  BookingStatus status;

  // Who booked
  final BookingGuest guest;

  // Where / what
  final String businessId;
  final String businessName;
  final String? listingName;   // e.g. "Chef's Tasting Menu", "Deluxe Suite"
  final String? tableOrRoom;   // e.g. "Table 7", "Room 402"

  // Timing
  final DateTime createdAt;
  final DateTime visitDate;
  final String timeSlot;       // "8:00 PM – 10:00 PM" or "Check-in: 3:00 PM"
  final int? durationMinutes;

  // Details
  final int guestCount;
  final String? specialRequests;
  final String? declineReason;
  final String? cancellationReason;

  // Payment
  final BookingPayment payment;

  // Flags
  final bool isOutgoing;       // true = owner booked elsewhere as a regular user
  final bool isReviewed;       // guest left a review after visit
  final DateTime? updatedAt;

  BookingModel({
    required this.id,
    required this.type,
    required this.status,
    required this.guest,
    required this.businessId,
    required this.businessName,
    this.listingName,
    this.tableOrRoom,
    required this.createdAt,
    required this.visitDate,
    required this.timeSlot,
    this.durationMinutes,
    required this.guestCount,
    this.specialRequests,
    this.declineReason,
    this.cancellationReason,
    required this.payment,
    this.isOutgoing = false,
    this.isReviewed = false,
    this.updatedAt,
  });

  // ── Derived helpers ──────────────────────────────────────────────────────────

  bool get isToday {
    final now = DateTime.now();
    return visitDate.year == now.year &&
        visitDate.month == now.month &&
        visitDate.day == now.day;
  }

  bool get isPast => visitDate.isBefore(DateTime.now());
  bool get isFuture => visitDate.isAfter(DateTime.now());
  bool get hasSpecialRequests =>
      specialRequests != null && specialRequests!.trim().isNotEmpty;

  String get guestCountLabel =>
      '$guestCount ${guestCount == 1 ? 'guest' : 'guests'}';

  String get shortId => id.length > 7 ? id.substring(id.length - 7) : id;

  // ── copyWith ─────────────────────────────────────────────────────────────────

  BookingModel copyWith({
    BookingStatus? status,
    String? declineReason,
    String? cancellationReason,
    DateTime? updatedAt,
    bool? isReviewed,
  }) {
    return BookingModel(
      id: id,
      type: type,
      status: status ?? this.status,
      guest: guest,
      businessId: businessId,
      businessName: businessName,
      listingName: listingName,
      tableOrRoom: tableOrRoom,
      createdAt: createdAt,
      visitDate: visitDate,
      timeSlot: timeSlot,
      durationMinutes: durationMinutes,
      guestCount: guestCount,
      specialRequests: specialRequests,
      declineReason: declineReason ?? this.declineReason,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      payment: payment,
      isOutgoing: isOutgoing,
      isReviewed: isReviewed ?? this.isReviewed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ── JSON ─────────────────────────────────────────────────────────────────────

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      type: BookingType.values.firstWhere(
          (e) => e.name == json['type'], orElse: () => BookingType.restaurant),
      status: BookingStatus.values.firstWhere(
          (e) => e.name == json['status'], orElse: () => BookingStatus.pending),
      guest: BookingGuest.fromJson(json['guest'] as Map<String, dynamic>),
      businessId: json['business_id'] as String,
      businessName: json['business_name'] as String,
      listingName: json['listing_name'] as String?,
      tableOrRoom: json['table_or_room'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      visitDate: DateTime.parse(json['visit_date'] as String),
      timeSlot: json['time_slot'] as String,
      durationMinutes: json['duration_minutes'] as int?,
      guestCount: json['guest_count'] as int? ?? 1,
      specialRequests: json['special_requests'] as String?,
      declineReason: json['decline_reason'] as String?,
      cancellationReason: json['cancellation_reason'] as String?,
      payment: BookingPayment.fromJson(
          json['payment'] as Map<String, dynamic>? ?? {}),
      isOutgoing: json['is_outgoing'] as bool? ?? false,
      isReviewed: json['is_reviewed'] as bool? ?? false,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'status': status.name,
    'guest': guest.toJson(),
    'business_id': businessId,
    'business_name': businessName,
    'listing_name': listingName,
    'table_or_room': tableOrRoom,
    'created_at': createdAt.toIso8601String(),
    'visit_date': visitDate.toIso8601String(),
    'time_slot': timeSlot,
    'duration_minutes': durationMinutes,
    'guest_count': guestCount,
    'special_requests': specialRequests,
    'decline_reason': declineReason,
    'cancellation_reason': cancellationReason,
    'payment': payment.toJson(),
    'is_outgoing': isOutgoing,
    'is_reviewed': isReviewed,
    'updated_at': updatedAt?.toIso8601String(),
  };

  @override
  String toString() => 'BookingModel($id, $status, ${guest.name})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is BookingModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}