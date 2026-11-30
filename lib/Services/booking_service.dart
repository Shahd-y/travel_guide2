import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class BookingService extends BaseApiService {
  BookingService({super.apiClient});

  Future<List<HotelRoomType>> getHotelRoomTypes(
    String hotelId, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/hotels/$hotelId/rooms',
        bearerToken: token,
      );

      return ApiClient.unwrapList(response)
          .map((item) => HotelRoomType.fromJson(ApiClient.asMap(item)))
          .toList(growable: false);
    } catch (error) {
      logServiceError('getHotelRoomTypes', error);
      rethrow;
    }
  }

  Future<HotelBookingResponse> createHotelBooking(
    HotelBookingRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/bookings/store',
        bearerToken: token,
        body: request.toJson(),
      );

      return HotelBookingResponse.fromJson(ApiClient.unwrapObject(response));
    } catch (error) {
      logServiceError('createHotelBooking', error);
      rethrow;
    }
  }

  Future<List<String>> getRestaurantBookedTimes(
    String restaurantId,
    DateTime date, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/restaurants/$restaurantId/booked-times',
        bearerToken: token,
        queryParameters: {'date': _dateOnly(date)},
      );

      return _parseBookedTimes(response);
    } catch (error) {
      logServiceError('getRestaurantBookedTimes', error);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableRestaurantTables(
    String restaurantId,
    DateTime date,
    String time, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/restaurants/$restaurantId/available-tables',
        bearerToken: token,
        queryParameters: {'date': _dateOnly(date), 'time': time},
      );
      return ApiClient.unwrapList(
        response,
      ).map((item) => ApiClient.asMap(item)).toList(growable: false);
    } catch (error) {
      logServiceError('getAvailableRestaurantTables', error);
      rethrow;
    }
  }

  Future<RestaurantReservationResponse> createRestaurantReservation(
    RestaurantReservationRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/restaurant/book',
        bearerToken: token,
        body: request.toJson(),
      );

      return RestaurantReservationResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('createRestaurantReservation', error);
      rethrow;
    }
  }

  Future<AttractionBookingResponse> createAttractionBooking(
    AttractionBookingRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/attractions/book',
        bearerToken: token,
        body: request.toJson(),
      );

      return AttractionBookingResponse.fromJson(
        ApiClient.unwrapObject(response),
      );
    } catch (error) {
      logServiceError('createAttractionBooking', error);
      rethrow;
    }
  }

  Future<TourBookingResponse> createTourBooking(
    TourBookingRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/tours/book',
        bearerToken: token,
        body: request.toJson(),
      );

      return TourBookingResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('createTourBooking', error);
      rethrow;
    }
  }

  Future<List<UserBooking>> getMyBookings({String? bearerToken}) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get('/my-bookings', bearerToken: token);

      return ApiClient.unwrapList(response)
          .map((item) => UserBooking.fromJson(ApiClient.asMap(item)))
          .toList(growable: false);
    } catch (error) {
      logServiceError('getMyBookings', error);
      rethrow;
    }
  }

  Future<void> cancelUserBooking(
    String bookingType,
    String bookingId, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      await apiClient.post(
        '/bookings/cancel/$bookingType/$bookingId',
        bearerToken: token,
      );
    } catch (error) {
      logServiceError('cancelUserBooking', error);
      rethrow;
    }
  }
}

class HotelRoomType {
  const HotelRoomType({
    required this.id,
    required this.name,
    required this.pricePerNight,
    this.capacity,
    this.bedType,
    this.availableRooms,
    this.image,
    this.amenities = const [],
    this.displayPrice,
  });

  final String id;
  final String name;
  final double pricePerNight;
  final int? capacity;
  final String? bedType;
  final int? availableRooms;
  final String? image;
  final List<String> amenities;
  final String? displayPrice;

  bool get isAvailable => (availableRooms ?? 1) > 0;

  factory HotelRoomType.fromJson(Map<String, dynamic> json) {
    return HotelRoomType(
      id: json['id'].toString(),
      name: json['name']?.toString() ?? 'Room',
      pricePerNight:
          _parseDouble(json['price_per_night']) ??
          _parseDouble(json['price']) ??
          _parseDouble(json['price_in_usd']) ??
          0,
      capacity: _parseInt(json['capacity']),
      bedType: json['bed_type']?.toString(),
      availableRooms: _parseInt(json['available_rooms']),
      image: json['room_image']?.toString() ?? json['image']?.toString(),
      amenities: _parseAmenities(json['amenities']),
      displayPrice: json['price_in_usd']?.toString(),
    );
  }
}

class HotelBookingRequest {
  const HotelBookingRequest({
    required this.hotelId,
    required this.roomTypeId,
    required this.checkIn,
    required this.checkOut,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.roomsCount,
    required this.adultsCount,
    required this.childrenCount,
    this.specialRequests,
    this.userId,
  });

  final String hotelId;
  final String roomTypeId;
  final DateTime checkIn;
  final DateTime checkOut;
  final String fullName;
  final String email;
  final String phone;
  final int roomsCount;
  final int adultsCount;
  final int childrenCount;
  final String? specialRequests;
  final String? userId;

  Map<String, dynamic> toJson() {
    return {
      if (userId != null && userId!.isNotEmpty && userId != '0')
        'user_id': userId,
      'hotel_id': hotelId,
      'room_type_id': roomTypeId,
      'check_in': _dateOnly(checkIn),
      'check_out': _dateOnly(checkOut),
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'rooms_count': roomsCount,
      'adults_count': adultsCount,
      'children_count': childrenCount,
      if (specialRequests != null && specialRequests!.trim().isNotEmpty)
        'special_requests': specialRequests!.trim(),
    };
  }
}

class HotelBookingResponse {
  const HotelBookingResponse({
    required this.bookingId,
    required this.reference,
    required this.nights,
    this.displayPrice,
    this.checkIn,
    this.checkOut,
  });

  final String bookingId;
  final String reference;
  final int nights;
  final String? displayPrice;
  final String? checkIn;
  final String? checkOut;

  factory HotelBookingResponse.fromJson(Map<String, dynamic> json) {
    return HotelBookingResponse(
      bookingId: json['booking_id']?.toString() ?? json['id']?.toString() ?? '',
      reference:
          json['reference']?.toString() ??
          json['booking_ref']?.toString() ??
          json['booking_reference']?.toString() ??
          '',
      nights: _parseInt(json['nights']) ?? 0,
      displayPrice: json['display_price']?.toString(),
      checkIn: json['check_in']?.toString(),
      checkOut: json['check_out']?.toString(),
    );
  }
}

class RestaurantReservationRequest {
  const RestaurantReservationRequest({
    required this.restaurantId,
    required this.date,
    required this.time,
    required this.guestsCount,
    required this.seatingArea,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.tableId,
    this.occasion,
    this.specialRequests,
  });

  final String restaurantId;
  final DateTime date;
  final String time;
  final int guestsCount;
  final String seatingArea;
  final String fullName;
  final String email;
  final String phone;
  final String tableId;
  final String? occasion;
  final String? specialRequests;

  Map<String, dynamic> toJson() {
    return {
      'restaurant_id': restaurantId,
      'check_in': _dateOnly(date),
      'booking_time': time,
      'adults_count': guestsCount,
      'children_count': 0,
      'seating_area': seatingArea,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'restaurant_table_id': tableId,
      'occasion': (occasion == null || occasion!.trim().isEmpty)
          ? 'None'
          : occasion!.trim(),
      if (specialRequests != null && specialRequests!.trim().isNotEmpty)
        'special_requests': specialRequests!.trim(),
    };
  }
}

class RestaurantReservationResponse {
  const RestaurantReservationResponse({
    required this.bookingId,
    required this.reference,
    this.status,
    this.totalPrice,
  });

  final String bookingId;
  final String reference;
  final String? status;
  final double? totalPrice;

  factory RestaurantReservationResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final dataMap = data is Map ? data.cast<String, dynamic>() : json;

    return RestaurantReservationResponse(
      bookingId:
          dataMap['booking_id']?.toString() ??
          dataMap['id']?.toString() ??
          json['booking_id']?.toString() ??
          json['id']?.toString() ??
          '',
      reference:
          json['booking_ref']?.toString() ??
          json['reservation_code']?.toString() ??
          dataMap['booking_ref']?.toString() ??
          dataMap['reference']?.toString() ??
          dataMap['booking_reference']?.toString() ??
          '',
      status:
          dataMap['status']?.toString() ??
          json['reservation_status']?.toString() ??
          json['status']?.toString(),
      totalPrice: _parseDouble(dataMap['total_price'] ?? json['total_price']),
    );
  }
}

class AttractionBookingRequest {
  const AttractionBookingRequest({
    required this.attractionId,
    required this.visitDate,
    required this.selectedSession,
    required this.adultQty,
    required this.childQty,
    required this.seniorQty,
    required this.leadFullName,
    required this.leadEmail,
    required this.leadPhone,
    required this.subtotal,
    required this.serviceFee,
    required this.totalPrice,
    this.userId,
  });

  final String attractionId;
  final DateTime visitDate;
  final String selectedSession;
  final int adultQty;
  final int childQty;
  final int seniorQty;
  final String leadFullName;
  final String leadEmail;
  final String leadPhone;
  final double subtotal;
  final double serviceFee;
  final double totalPrice;
  final String? userId;

  int get ticketsCount => adultQty + childQty + seniorQty;

  Map<String, dynamic> toJson() {
    return {
      if (userId != null && userId!.isNotEmpty && userId != '0')
        'user_id': userId,
      'attraction_id': attractionId,
      'visit_date': _dateOnly(visitDate),
      'selected_session': selectedSession,
      'adult_qty': adultQty,
      'child_qty': childQty,
      'senior_qty': seniorQty,
      'tickets_count': ticketsCount,
      'lead_full_name': leadFullName,
      'lead_email': leadEmail,
      'lead_phone': leadPhone,
      'subtotal': subtotal,
      'service_fee': serviceFee,
      'total_price': totalPrice,
    };
  }
}

class AttractionBookingResponse {
  const AttractionBookingResponse({
    required this.bookingId,
    required this.reference,
    this.attractionName,
    this.ticketsCount,
  });

  final String bookingId;
  final String reference;
  final String? attractionName;
  final String? ticketsCount;

  factory AttractionBookingResponse.fromJson(Map<String, dynamic> json) {
    return AttractionBookingResponse(
      bookingId: json['booking_id']?.toString() ?? json['id']?.toString() ?? '',
      reference:
          json['reference']?.toString() ??
          json['booking_ref']?.toString() ??
          json['booking_reference']?.toString() ??
          '',
      attractionName: json['attraction_name']?.toString(),
      ticketsCount: json['tickets_count']?.toString(),
    );
  }
}

class TourBookingRequest {
  const TourBookingRequest({
    required this.tourId,
    required this.ticketsCount,
    required this.bookingDate,
    this.userId,
    this.promoCode,
  });

  final String tourId;
  final int ticketsCount;
  final DateTime bookingDate;
  final String? userId;
  final String? promoCode;

  Map<String, dynamic> toJson() {
    return {
      if (userId != null && userId!.isNotEmpty && userId != '0')
        'user_id': userId,
      'tour_id': tourId,
      'tickets_count': ticketsCount,
      'booking_date': _dateOnly(bookingDate),
      if (promoCode != null && promoCode!.trim().isNotEmpty)
        'promo_code': promoCode!.trim(),
    };
  }
}

class TourBookingResponse {
  const TourBookingResponse({
    required this.ticketId,
    required this.ticketCode,
    this.tourName,
    this.bookingDate,
    this.bookingTime,
    this.numberOfPersons,
    this.formattedTotal,
    this.originalFormattedTotal,
    this.discountFormatted,
    this.promoApplied = false,
    this.promoError,
    this.message,
  });

  final String ticketId;
  final String ticketCode;
  final String? tourName;
  final String? bookingDate;
  final String? bookingTime;
  final String? numberOfPersons;
  final String? formattedTotal;
  final String? originalFormattedTotal;
  final String? discountFormatted;
  final bool promoApplied;
  final String? promoError;
  final String? message;

  factory TourBookingResponse.fromJson(Map<String, dynamic> json) {
    final ticketData = json['ticket_data'];
    final ticketMap = ticketData is Map
        ? ticketData.cast<String, dynamic>()
        : json;
    final promoData = json['promo_status'];
    final promoMap = promoData is Map
        ? promoData.cast<String, dynamic>()
        : const <String, dynamic>{};

    return TourBookingResponse(
      ticketId:
          ticketMap['ticket_id']?.toString() ??
          ticketMap['booking_id']?.toString() ??
          ticketMap['id']?.toString() ??
          '',
      ticketCode:
          ticketMap['ticket_code']?.toString() ??
          ticketMap['ticket_reference']?.toString() ??
          ticketMap['reference']?.toString() ??
          '',
      tourName: ticketMap['tour_name']?.toString(),
      bookingDate: ticketMap['booking_date']?.toString(),
      bookingTime: ticketMap['booking_time']?.toString(),
      numberOfPersons: ticketMap['number_of_persons']?.toString(),
      formattedTotal: ticketMap['formatted_total']?.toString(),
      originalFormattedTotal: promoMap['original_formatted_total']?.toString(),
      discountFormatted: promoMap['discount']?.toString(),
      promoApplied: promoMap['is_applied'] == true,
      promoError: promoMap['error_message']?.toString(),
      message: json['message']?.toString(),
    );
  }
}

class UserBooking {
  const UserBooking({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.placeImage,
    required this.placeLocation,
    required this.bookingType,
    required this.status,
    required this.bookingRef,
    required this.details,
    required this.createdAt,
  });

  final String id;
  final String placeId;
  final String placeName;
  final String placeImage;
  final String placeLocation;
  final String bookingType;
  final String status;
  final String bookingRef;
  final Map<String, String> details;
  final DateTime createdAt;

  factory UserBooking.fromJson(Map<String, dynamic> json) {
    final type = _normalizeBookingType(json['type'] ?? json['booking_type']);
    final details = _parseBookingDetails(json);

    return UserBooking(
      id: json['id']?.toString() ?? '',
      placeId:
          json['place_id']?.toString() ??
          json['hotel_id']?.toString() ??
          json['restaurant_id']?.toString() ??
          json['attraction_id']?.toString() ??
          json['tour_id']?.toString() ??
          json['id']?.toString() ??
          '',
      placeName:
          json['place_name']?.toString() ??
          json['name']?.toString() ??
          json['tour_name']?.toString() ??
          '',
      placeImage:
          json['place_image']?.toString() ??
          json['image_url']?.toString() ??
          json['image']?.toString() ??
          '',
      placeLocation:
          json['place_location']?.toString() ??
          json['location']?.toString() ??
          '',
      bookingType: type,
      status: _normalizeBookingStatus(json['status']),
      bookingRef:
          json['booking_reference']?.toString() ??
          json['booking_ref']?.toString() ??
          json['ticket_reference']?.toString() ??
          json['reservation_id']?.toString() ??
          '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      details: details,
    );
  }
}

String _dateOnly(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

String _normalizeBookingType(dynamic value) {
  final type = value?.toString().toLowerCase().trim() ?? '';
  if (type.contains('restaurant')) return 'restaurant';
  if (type.contains('attraction')) return 'attraction';
  if (type.contains('tour')) return 'tour';
  return 'hotel';
}

String _normalizeBookingStatus(dynamic value) {
  final status = value?.toString().toLowerCase().trim() ?? '';
  if (status == 'cancelled' || status == 'canceled') return 'cancelled';
  if (status == 'completed') return 'completed';
  return 'upcoming';
}

Map<String, String> _parseBookingDetails(Map<String, dynamic> json) {
  final details = <String, String>{};
  final rawDetails = json['details'];
  if (rawDetails is Map) {
    rawDetails.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        details[key.toString()] = value.toString();
      }
    });
  }

  void addDetail(String label, dynamic value) {
    if (value != null && value.toString().isNotEmpty) {
      details.putIfAbsent(label, () => value.toString());
    }
  }

  addDetail('Date', json['date'] ?? json['booking_date'] ?? json['check_in']);
  addDetail('Time', json['time'] ?? json['booking_time']);
  addDetail('Check-out', json['check_out']);
  addDetail('Nights', json['nights']);
  addDetail('Guests', json['guests'] ?? json['number_of_persons']);
  addDetail('Total', json['formatted_total'] ?? json['total_amount']);

  return details;
}

List<String> _parseBookedTimes(dynamic response) {
  final data = ApiClient.unwrapData(response);
  dynamic values = data;

  if (data is Map) {
    final map = data.cast<String, dynamic>();
    values =
        map['booked_times'] ??
        map['times'] ??
        map['unavailable_times'] ??
        map['reservations'];
  }

  if (values is List) {
    return values
        .map((item) {
          if (item is Map) {
            final map = item.cast<String, dynamic>();
            return map['time'] ??
                map['booking_time'] ??
                map['reservation_time'] ??
                item;
          }
          return item;
        })
        .where((item) => item != null)
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  return const [];
}

List<String> _parseAmenities(dynamic value) {
  if (value is List) {
    return value
        .where((item) => item != null)
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  if (value is String && value.trim().isNotEmpty) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  return const [];
}

int? _parseInt(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value.toString());
}

double? _parseDouble(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is num) {
    return value.toDouble();
  }

  final normalized = value.toString().replaceAll(RegExp(r'[^0-9.-]'), '');
  return double.tryParse(normalized);
}
