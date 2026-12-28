import 'package:cleana/models/app_notification.dart';
import 'package:cleana/services/notification_service.dart';
import 'package:cleana/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationService', () {
    test('seeds notifications, tracks unread, adds, and persists updates',
        () async {
      final storage = InMemoryStorageService();
      final service = NotificationService(storage);
      await service.load();

      expect(service.allNotifications, isNotEmpty);
      final initialUnread = service.unreadCount;
      expect(initialUnread, greaterThan(0));

      final firstUnread =
          service.allNotifications.firstWhere((n) => !n.isRead);
      await service.markAsRead(firstUnread.id);
      expect(service.unreadCount, initialUnread - 1);

      await service.addAnnouncement(
        title: 'New Cleanup Alert',
        message: 'Join us this weekend at Besant Nagar.',
        type: NotificationType.announcement,
        campaignId: 'besant_street',
      );
      expect(service.allNotifications.first.title, 'New Cleanup Alert');

      await service.markAllAsRead();
      expect(service.unreadCount, 0);

      final firstId = service.allNotifications.first.id;
      await service.dismiss(firstId);
      expect(service.allNotifications.any((n) => n.id == firstId), isFalse);

      // Verify persisted state reloads cleanly.
      final reloaded = NotificationService(storage);
      await reloaded.load();
      expect(reloaded.unreadCount, 0);
    });
  });
}
