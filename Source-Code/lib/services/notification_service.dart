import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/app_notification.dart';
import 'storage_service.dart';

/// Manages persisted campaign announcements, reminders, and important updates.
class NotificationService extends ChangeNotifier {
  NotificationService(this._storage);

  final StorageService _storage;
  final List<AppNotification> _items = [];

  List<AppNotification> get allNotifications => List.unmodifiable(_items);
  int get unreadCount => _items.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;

  Future<void> load() async {
    final raw = _storage.getString(AppConstants.notificationsStorageKey);
    _items.clear();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            _items.add(AppNotification.fromJson(entry));
          }
        }
      } catch (_) {
        _items.clear();
      }
    }

    if (_items.isEmpty) {
      _items.addAll(_seedNotifications());
      await _persist();
    }
    notifyListeners();
  }

  Future<void> addAnnouncement({
    required String title,
    required String message,
    NotificationType type = NotificationType.announcement,
    String? campaignId,
  }) async {
    final created = AppNotification(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      message: message.trim(),
      type: type,
      timeLabel: 'Just now',
      campaignId: campaignId,
    );
    _items.insert(0, created);
    await _persist();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _items.indexWhere((n) => n.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].copyWith(isRead: true);
    await _persist();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    await _persist();
    notifyListeners();
  }

  Future<void> dismiss(String id) async {
    final before = _items.length;
    _items.removeWhere((n) => n.id == id);
    if (_items.length == before) return;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() {
    final encoded = jsonEncode(_items.map((n) => n.toJson()).toList());
    return _storage.setString(AppConstants.notificationsStorageKey, encoded);
  }

  static List<AppNotification> _seedNotifications() => const [
        AppNotification(
          id: 'n_marina_new',
          title: 'New Campaign: Marina Beach Sunrise Drive',
          message:
              'Registration is open for Zone 4 shoreline cleanup on Jan 3. Only 8 volunteer spots left!',
          type: NotificationType.announcement,
          timeLabel: '12m ago',
          campaignId: 'marina_sunrise',
        ),
        AppNotification(
          id: 'n_guindy_supplies',
          title: 'Important Update: Supplies Confirmed',
          message:
              'Reusable gloves, sorting sacks, and refillable water stations are ready at Guindy Park Gate 2.',
          type: NotificationType.update,
          timeLabel: '2h ago',
          campaignId: 'guindy_park',
        ),
        AppNotification(
          id: 'n_adyar_reminder',
          title: 'Reminder: Adyar Riverbank Restore',
          message:
              'Please arrive 10 minutes early for the safety briefing before the 6:45 AM start.',
          type: NotificationType.reminder,
          timeLabel: '5h ago',
          campaignId: 'adyar_riverbank',
        ),
        AppNotification(
          id: 'n_milestone',
          title: 'Community Milestone: 1,420 kg Cleared',
          message:
              'Together we reached 94% of the December waste-clearing goal across 9 neighborhood zones!',
          type: NotificationType.announcement,
          timeLabel: '1d ago',
          isRead: true,
        ),
        AppNotification(
          id: 'n_besant_update',
          title: 'Route Update: Besant Nagar Greening',
          message:
              'The meeting point has moved to the shaded corner near 2nd Avenue bus stop.',
          type: NotificationType.update,
          timeLabel: '2d ago',
          campaignId: 'besant_street',
          isRead: true,
        ),
      ];
}
