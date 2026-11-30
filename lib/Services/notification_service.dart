import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class NotificationService extends BaseApiService {
  NotificationService({super.apiClient});

  Future<List<AppNotification>> getNotifications({
    String? bearerToken,
    String? userId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final resolvedUserId =
          userId ?? (await AuthService.getSessionData())['user_id'];
      final response = await apiClient.get(
        '/notifications',
        bearerToken: token,
        queryParameters: {
          if (resolvedUserId != null &&
              resolvedUserId.isNotEmpty &&
              resolvedUserId != '0')
            'user_id': resolvedUserId,
        },
      );

      return _parseNotificationList(response);
    } catch (error) {
      logServiceError('getNotifications', error);
      rethrow;
    }
  }

  Future<NotificationActionResponse> markRead({
    String? bearerToken,
    String? userId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final resolvedUserId =
          userId ?? (await AuthService.getSessionData())['user_id'];
      final response = await apiClient.post(
        '/notifications/mark-read',
        bearerToken: token,
        body: {
          if (resolvedUserId != null &&
              resolvedUserId.isNotEmpty &&
              resolvedUserId != '0')
            'user_id': resolvedUserId,
        },
      );

      return NotificationActionResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('markRead', error);
      rethrow;
    }
  }

  Future<NotificationActionResponse> markAllAsRead({
    String? bearerToken,
    String? userId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final resolvedUserId =
          userId ?? (await AuthService.getSessionData())['user_id'];
      final response = await apiClient.post(
        '/notifications/mark-all-as-read',
        bearerToken: token,
        body: {
          if (resolvedUserId != null &&
              resolvedUserId.isNotEmpty &&
              resolvedUserId != '0')
            'user_id': resolvedUserId,
        },
      );

      return NotificationActionResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('markAllAsRead', error);
      rethrow;
    }
  }

  Future<NotificationActionResponse> markNotificationAsRead(
    String notificationId, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/notifications/$notificationId/mark-as-read',
        bearerToken: token,
      );

      return NotificationActionResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('markNotificationAsRead', error);
      rethrow;
    }
  }

  Future<TabbedNotifications> getTabNotifications({
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/user/notifications/list',
        bearerToken: token,
      );

      final map = ApiClient.asMap(response);
      final tabs = ApiClient.asMap(map['tabs']);

      return TabbedNotifications(
        unreadCount: _parseInt(map['unread_count']) ?? 0,
        all: _parseList(tabs['all']),
        booking: _parseList(tabs['booking']),
        reviews: _parseList(tabs['reviews']),
        system: _parseList(tabs['system']),
      );
    } catch (error) {
      logServiceError('getTabNotifications', error);
      rethrow;
    }
  }

  List<AppNotification> _parseList(dynamic list) {
    if (list is! List) return const [];
    return list
        .map((item) => AppNotification.fromJson(ApiClient.asMap(item)))
        .toList(growable: false);
  }

  int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  List<AppNotification> _parseNotificationList(dynamic response) {
    return _unwrapNotifications(response)
        .map((item) => AppNotification.fromJson(ApiClient.asMap(item)))
        .toList(growable: false);
  }

  List<dynamic> _unwrapNotifications(dynamic response) {
    final data = ApiClient.unwrapData(response);

    if (data is Map) {
      final map = data.cast<String, dynamic>();
      final notifications = map['notifications'];
      if (notifications is List) {
        return notifications;
      }

      final nestedData = map['data'];
      if (nestedData is List) {
        return nestedData;
      }
    }

    if (response is Map) {
      final notifications = response.cast<String, dynamic>()['notifications'];
      if (notifications is List) {
        return notifications;
      }
    }

    return ApiClient.asList(data);
  }
}

class TabbedNotifications {
  const TabbedNotifications({
    required this.unreadCount,
    required this.all,
    required this.booking,
    required this.reviews,
    required this.system,
  });

  final int unreadCount;
  final List<AppNotification> all;
  final List<AppNotification> booking;
  final List<AppNotification> reviews;
  final List<AppNotification> system;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.createdAt,
    this.readAt,
    this.bookingInfo,
    this.reviewId,
    this.rawData = const {},
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final String? createdAt;
  final String? readAt;
  final Map<String, dynamic>? bookingInfo;
  final String? reviewId;
  final Map<String, dynamic> rawData;

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    bool? isRead,
    String? createdAt,
    String? readAt,
    Map<String, dynamic>? bookingInfo,
    String? reviewId,
    Map<String, dynamic>? rawData,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      bookingInfo: bookingInfo ?? this.bookingInfo,
      reviewId: reviewId ?? this.reviewId,
      rawData: rawData ?? this.rawData,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final bookingInfo = json['booking_info'];
    final readAt = json['read_at']?.toString();

    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body:
          json['body']?.toString() ??
          json['message']?.toString() ??
          json['description']?.toString() ??
          '',
      type: json['type']?.toString() ?? 'system',
      isRead:
          _parseBool(json['is_read']) ?? (readAt != null && readAt.isNotEmpty),
      createdAt:
          json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          json['date']?.toString(),
      readAt: readAt,
      bookingInfo: bookingInfo is Map
          ? bookingInfo.cast<String, dynamic>()
          : null,
      reviewId: json['review_id']?.toString(),
      rawData: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
      if (readAt != null) 'read_at': readAt,
      if (bookingInfo != null) 'booking_info': bookingInfo,
      if (reviewId != null) 'review_id': reviewId,
    };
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

class NotificationActionResponse {
  const NotificationActionResponse({required this.status, this.message});

  final bool status;
  final String? message;

  factory NotificationActionResponse.fromJson(Map<String, dynamic> json) {
    return NotificationActionResponse(
      status: AppNotification._parseBool(json['status']) ?? true,
      message: json['message']?.toString(),
    );
  }
}
