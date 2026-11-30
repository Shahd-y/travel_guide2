import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class NotificationSettingsService extends BaseApiService {
  NotificationSettingsService({super.apiClient});

  static const pushNotificationsKey = 'push_notifications';
  static const tripUpdatesKey = 'trip_updates';
  static const promotionsKey = 'promotions';

  Future<NotificationSettings> getSettings({String? bearerToken}) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.get(
        '/notification-settings',
        bearerToken: token,
      );

      return NotificationSettings.fromJson(ApiClient.unwrapObject(response));
    } catch (error) {
      logServiceError('getSettings', error);
      rethrow;
    }
  }

  Future<NotificationSettings> updateSetting({
    required String key,
    required bool value,
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/notification-settings/update',
        bearerToken: token,
        body: {'setting_key': key, 'setting_value': value},
      );

      return NotificationSettings.fromJson(ApiClient.unwrapObject(response));
    } catch (error) {
      logServiceError('updateSetting', error);
      rethrow;
    }
  }
}

class NotificationSettings {
  const NotificationSettings({
    required this.pushNotifications,
    required this.tripUpdates,
    required this.promotions,
  });

  final bool pushNotifications;
  final bool tripUpdates;
  final bool promotions;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      pushNotifications:
          _parseBool(json[NotificationSettingsService.pushNotificationsKey]) ??
          true,
      tripUpdates:
          _parseBool(json[NotificationSettingsService.tripUpdatesKey]) ?? true,
      promotions:
          _parseBool(json[NotificationSettingsService.promotionsKey]) ?? false,
    );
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
