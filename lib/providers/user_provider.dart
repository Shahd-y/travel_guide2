import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Services/notification_settings_service.dart';
import '../Services/api_client.dart';

class UserProvider extends ChangeNotifier {
  Uint8List? _profileImageBytes;
  final ImagePicker _picker = ImagePicker();
  final NotificationSettingsService _notificationSettingsService =
      NotificationSettingsService();

  bool _pushNotifications = true;
  bool _tripUpdates = true;
  bool _promotions = false;
  bool _isLoadingNotificationSettings = false;
  String? _notificationSettingsError;

  Uint8List? get profileImageBytes => _profileImageBytes;
  bool get pushNotifications => _pushNotifications;
  bool get tripUpdates => _tripUpdates;
  bool get promotions => _promotions;
  bool get isLoadingNotificationSettings => _isLoadingNotificationSettings;
  String? get notificationSettingsError => _notificationSettingsError;

  Future<void> loadSavedImage() async {
    // Local file paths are not portable to Flutter Web.
  }

  Future<void> loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _pushNotifications =
        prefs.getBool(NotificationSettingsService.pushNotificationsKey) ?? true;
    _tripUpdates =
        prefs.getBool(NotificationSettingsService.tripUpdatesKey) ?? true;
    _promotions =
        prefs.getBool(NotificationSettingsService.promotionsKey) ?? false;
    _isLoadingNotificationSettings = true;
    _notificationSettingsError = null;
    notifyListeners();

    try {
      final settings = await _notificationSettingsService.getSettings();
      _applyNotificationSettings(settings);
      await _cacheNotificationSettings();
      _notificationSettingsError = null;
    } catch (error) {
      _notificationSettingsError = apiErrorMessage(error);
      debugPrint('UserProvider.loadNotificationSettings error: $error');
    } finally {
      _isLoadingNotificationSettings = false;
      notifyListeners();
    }
  }

  Future<XFile?> pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (image != null) {
      _profileImageBytes = await image.readAsBytes();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', image.path);

      notifyListeners();
      return image;
    }

    return null;
  }

  Future<void> updateNotificationSettings({
    bool? push,
    bool? trip,
    bool? promo,
  }) async {
    final previousSettings = NotificationSettings(
      pushNotifications: _pushNotifications,
      tripUpdates: _tripUpdates,
      promotions: _promotions,
    );

    if (push != null) _pushNotifications = push;
    if (trip != null) _tripUpdates = trip;
    if (promo != null) _promotions = promo;
    _notificationSettingsError = null;

    await _cacheNotificationSettings();
    notifyListeners();

    try {
      if (push != null) {
        _applyNotificationSettings(
          await _notificationSettingsService.updateSetting(
            key: NotificationSettingsService.pushNotificationsKey,
            value: push,
          ),
        );
      }
      if (trip != null) {
        _applyNotificationSettings(
          await _notificationSettingsService.updateSetting(
            key: NotificationSettingsService.tripUpdatesKey,
            value: trip,
          ),
        );
      }
      if (promo != null) {
        _applyNotificationSettings(
          await _notificationSettingsService.updateSetting(
            key: NotificationSettingsService.promotionsKey,
            value: promo,
          ),
        );
      }

      await _cacheNotificationSettings();
      _notificationSettingsError = null;
    } catch (error) {
      _applyNotificationSettings(previousSettings);
      await _cacheNotificationSettings();
      _notificationSettingsError = apiErrorMessage(error);
      debugPrint('UserProvider.updateNotificationSettings error: $error');
    }

    notifyListeners();
  }

  void _applyNotificationSettings(NotificationSettings settings) {
    _pushNotifications = settings.pushNotifications;
    _tripUpdates = settings.tripUpdates;
    _promotions = settings.promotions;
  }

  Future<void> _cacheNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      NotificationSettingsService.pushNotificationsKey,
      _pushNotifications,
    );
    await prefs.setBool(
      NotificationSettingsService.tripUpdatesKey,
      _tripUpdates,
    );
    await prefs.setBool(NotificationSettingsService.promotionsKey, _promotions);
  }
}
