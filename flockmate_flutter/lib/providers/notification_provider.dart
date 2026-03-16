import 'package:flutter/material.dart';

enum NotificationType { success, warning, error, info }
enum NotificationCategory { cycle, supply, harvest, performance, general }

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final NotificationCategory category;
  final DateTime timestamp;
  bool read;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.category,
    required this.timestamp,
    this.read = false,
  });
}

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.read).length;

  void add({
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    NotificationCategory category = NotificationCategory.general,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: message,
        type: type,
        category: category,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].read = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (final n in _notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  void delete(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  /// Seed some demo notifications on first load
  void seedDemoNotifications() {
    if (_notifications.isNotEmpty) return;
    add(
      title: 'New Cycle Started',
      message: 'Farm A - Batch 2024-01 has been successfully created.',
      type: NotificationType.success,
      category: NotificationCategory.cycle,
    );
    add(
      title: 'High Mortality Alert',
      message: 'Mortality rate exceeded 3% in Farm B. Please investigate.',
      type: NotificationType.warning,
      category: NotificationCategory.performance,
    );
    add(
      title: 'Harvest Scheduled',
      message: 'Farm C harvest is scheduled for next Monday.',
      type: NotificationType.info,
      category: NotificationCategory.harvest,
    );
    add(
      title: 'Supply Delivered',
      message: 'Feed delivery confirmed for Farm A - 500 bags received.',
      type: NotificationType.success,
      category: NotificationCategory.supply,
    );
  }
}
