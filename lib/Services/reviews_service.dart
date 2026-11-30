import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class ReviewsService extends BaseApiService {
  ReviewsService({super.apiClient});

  Future<void> cancelReview(
    String reviewId, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      await apiClient.delete('/reviews/$reviewId', bearerToken: token);
    } catch (error) {
      logServiceError('cancelReview', error);
      rethrow;
    }
  }

  Future<List<ReviewModel>> getReviews({
    String? bearerToken,
    String? placeId,
    String? placeType,
    String? businessProfileId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/reviews',
        bearerToken: token,
        queryParameters: {
          ..._targetPayload(placeId: placeId, placeType: placeType),
          if (businessProfileId != null && businessProfileId.isNotEmpty)
            'business_profile_id': businessProfileId,
        },
      );

      return _parseReviewList(response);
    } catch (error) {
      logServiceError('getReviews', error);
      rethrow;
    }
  }

  Future<ReviewModel> createReview({
    required String placeId,
    required String placeType,
    required int rating,
    required String comment,
    String? bearerToken,
    String? guestName,
    String? businessProfileId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/reviews',
        bearerToken: token,
        body: ReviewRequest(
          placeId: placeId,
          placeType: placeType,
          rating: rating,
          comment: comment,
          guestName: guestName,
          businessProfileId: businessProfileId,
        ).toJson(),
      );

      return ReviewModel.fromJson(ApiClient.unwrapObject(response));
    } catch (error) {
      logServiceError('createReview', error);
      rethrow;
    }
  }

  Future<List<ReviewModel>> getBusinessReviews({
    String? bearerToken,
    String? businessProfileId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/business/reviews',
        bearerToken: token,
        queryParameters: {
          if (businessProfileId != null && businessProfileId.isNotEmpty)
            'business_profile_id': businessProfileId,
        },
      );

      return _parseReviewList(response);
    } catch (error) {
      logServiceError('getBusinessReviews', error);
      rethrow;
    }
  }

  Future<ReviewReplyResponse> replyToBusinessReview(
    String reviewId, {
    required String reply,
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/business/reviews/$reviewId/reply',
        bearerToken: token,
        body: {'reply': reply},
      );

      return ReviewReplyResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('replyToBusinessReview', error);
      rethrow;
    }
  }

  List<ReviewModel> _parseReviewList(dynamic response) {
    return _unwrapReviews(response)
        .map((item) => ReviewModel.fromJson(ApiClient.asMap(item)))
        .toList(growable: false);
  }

  List<dynamic> _unwrapReviews(dynamic response) {
    final data = ApiClient.unwrapData(response);

    if (data is Map) {
      final map = data.cast<String, dynamic>();
      final reviews = map['reviews'];
      if (reviews is List) {
        return reviews;
      }

      final nestedData = map['data'];
      if (nestedData is List) {
        return nestedData;
      }
    }

    return ApiClient.asList(data);
  }

  Map<String, dynamic> _targetPayload({
    required String? placeId,
    required String? placeType,
  }) {
    if (placeId == null || placeId.isEmpty) {
      return const {};
    }

    return switch (placeType) {
      'hotel' => {'hotel_id': placeId},
      'restaurant' => {'restaurant_id': placeId},
      'attraction' => {'attraction_id': placeId},
      'tour' => {'tour_id': placeId},
      _ => {'place_id': placeId},
    };
  }
}

class ReviewRequest {
  const ReviewRequest({
    required this.placeId,
    required this.placeType,
    required this.rating,
    required this.comment,
    this.guestName,
    this.businessProfileId,
  });

  final String placeId;
  final String placeType;
  final int rating;
  final String comment;
  final String? guestName;
  final String? businessProfileId;

  Map<String, dynamic> toJson() {
    final targetKey = switch (placeType.toLowerCase()) {
      'hotel' => 'hotel_id',
      'restaurant' => 'restaurant_id',
      'attraction' => 'attraction_id',
      'tour' => 'tour_id',
      _ => 'place_id',
    };
    return {
      targetKey: placeId,
      if (businessProfileId != null && businessProfileId!.trim().isNotEmpty)
        'business_profile_id': businessProfileId!.trim(),
      if (guestName != null && guestName!.trim().isNotEmpty)
        'guest_name': guestName!.trim(),
      'rating': rating,
      'comment': comment.trim(),
    };
  }
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    this.userId,
    this.guestName,
    this.placeId,
    this.placeType,
    this.businessProfileId,
    this.date,
    this.reply,
    this.replyDate,
    this.isApproved,
  });

  final String id;
  final int rating;
  final String comment;
  final String? userId;
  final String? guestName;
  final String? placeId;
  final String? placeType;
  final String? businessProfileId;
  final String? date;
  final String? reply;
  final String? replyDate;
  final bool? isApproved;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final target = _parseTarget(json);
    final user = json['user'];
    final userMap = user is Map ? user.cast<String, dynamic>() : null;
    
    // Priorities:
    // 1. user_name (explicitly set in ReviewController)
    // 2. user['name'] (relationship data)
    // 3. guest_name or guestName (passed from Flutter body, sometimes echoed back)
    // 4. Default to Guest
    String guestName = 'Guest';
    if (json['user_name'] != null && json['user_name'].toString().isNotEmpty) {
      guestName = json['user_name'].toString();
    } else if (userMap != null && userMap['name'] != null && userMap['name'].toString().isNotEmpty) {
      guestName = userMap['name'].toString();
    } else if (json['guestName'] != null) {
      guestName = json['guestName'].toString();
    } else if (json['guest_name'] != null) {
      guestName = json['guest_name'].toString();
    }

    return ReviewModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? userMap?['id']?.toString(),
      guestName: guestName,
      placeId: target.id,
      placeType: target.type,
      businessProfileId: json['business_profile_id']?.toString(),
      rating: _parseInt(json['rating']) ?? 0,
      comment:
          json['comment']?.toString() ??
          json['review']?.toString() ??
          json['body']?.toString() ??
          '',
      date:
          json['date']?.toString() ??
          json['created_at']?.toString() ??
          json['updated_at']?.toString(),
      reply: json['reply']?.toString(),
      replyDate:
          json['replyDate']?.toString() ??
          json['reply_date']?.toString() ??
          (json['reply'] == null ? null : json['updated_at']?.toString()),
      isApproved: _parseBool(json['is_approved']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      if (guestName != null) 'guest_name': guestName,
      if (placeId != null && placeType != null) '${placeType}_id': placeId,
      if (businessProfileId != null) 'business_profile_id': businessProfileId,
      'rating': rating,
      'comment': comment,
      if (date != null) 'created_at': date,
      if (reply != null) 'reply': reply,
      if (replyDate != null) 'reply_date': replyDate,
      if (isApproved != null) 'is_approved': isApproved,
    };
  }

  Map<String, dynamic> toProviderMap() {
    return {
      'id': id,
      'guestName': guestName ?? 'Guest',
      'placeId': placeId,
      'placeType': placeType,
      'businessProfileId': businessProfileId,
      'rating': rating,
      'date': date ?? '',
      'comment': comment,
      'reply': reply,
      'replyDate': replyDate,
    };
  }

  static _ReviewTarget _parseTarget(Map<String, dynamic> json) {
    const targets = [
      _ReviewTargetKey(type: 'hotel', key: 'hotel_id'),
      _ReviewTargetKey(type: 'restaurant', key: 'restaurant_id'),
      _ReviewTargetKey(type: 'attraction', key: 'attraction_id'),
      _ReviewTargetKey(type: 'tour', key: 'tour_id'),
      _ReviewTargetKey(type: 'place', key: 'place_id'),
    ];

    for (final target in targets) {
      final id = json[target.key];
      if (id != null) {
        return _ReviewTarget(type: target.type, id: id.toString());
      }
    }

    return const _ReviewTarget();
  }

  static int? _parseInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString());
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is bool) {
      return value;
    }

    if (value is num) {
      return value != 0;
    }

    final normalized = value.toString().toLowerCase();
    if (normalized == 'true' || normalized == '1') {
      return true;
    }
    if (normalized == 'false' || normalized == '0') {
      return false;
    }

    return null;
  }
}

class ReviewReplyResponse {
  const ReviewReplyResponse({required this.review, this.status, this.message});

  final ReviewModel review;
  final dynamic status;
  final String? message;

  factory ReviewReplyResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final dataMap = data is Map ? data.cast<String, dynamic>() : null;
    final review = dataMap?['review'];
    final reviewJson = review is Map
        ? review.cast<String, dynamic>()
        : dataMap ?? json;

    return ReviewReplyResponse(
      review: ReviewModel.fromJson(reviewJson),
      status: json['status'],
      message: json['message']?.toString(),
    );
  }
}

class _ReviewTarget {
  const _ReviewTarget({this.type, this.id});

  final String? type;
  final String? id;
}

class _ReviewTargetKey {
  const _ReviewTargetKey({required this.type, required this.key});

  final String type;
  final String key;
}
