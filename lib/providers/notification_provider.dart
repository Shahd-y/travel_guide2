import 'package:flutter/material.dart';
import '../Services/notification_service.dart';
import '../Services/api_client.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider({NotificationService? notificationService})
    : _service = notificationService ?? NotificationService();

  final NotificationService _service;
  
  int _unreadCount = 0;
  TabbedNotifications? _data;
  bool _isLoading = false;
  String? _error;

  int get unreadCount => _unreadCount;
  TabbedNotifications? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.getTabNotifications();
      _data = data;
      _unreadCount = data.unreadCount;
      _error = null;
    } catch (e) {
      _error = apiErrorMessage(e);
      _unreadCount = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _service.markAllAsRead();
      await refresh();
    } catch (e) {
      debugPrint('NotificationProvider.markAllAsRead error: $e');
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _service.markNotificationAsRead(id);
      await refresh();
    } catch (e) {
      debugPrint('NotificationProvider.markAsRead error: $e');
    }
  }
}
