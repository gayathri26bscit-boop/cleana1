import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../shared/widgets/empty_state_view.dart';

enum _NotifFilter { all, unread, announcements, updates }

/// Notification center showing new campaign announcements and important updates.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.notificationService,
    this.onOpenCampaign,
    this.onOpenAnnouncements,
  });

  final NotificationService notificationService;
  final ValueChanged<String>? onOpenCampaign;
  final VoidCallback? onOpenAnnouncements;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _NotifFilter _filter = _NotifFilter.all;

  List<AppNotification> _applyFilter(List<AppNotification> items) {
    return switch (_filter) {
      _NotifFilter.all => items,
      _NotifFilter.unread => items.where((n) => !n.isRead).toList(),
      _NotifFilter.announcements =>
        items.where((n) => n.type == NotificationType.announcement).toList(),
      _NotifFilter.updates => items
          .where(
            (n) =>
                n.type == NotificationType.update ||
                n.type == NotificationType.reminder,
          )
          .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.notificationService,
      builder: (context, _) {
        final service = widget.notificationService;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final visible = _applyFilter(service.allNotifications);
        final unread = service.unreadCount;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  unread == 0 ? 'All caught up' : '$unread unread update${unread == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: isDark ? AppColors.darkBorder : AppColors.borderLight,
              ),
            ),
            actions: [
              if (widget.onOpenAnnouncements != null)
                IconButton(
                  tooltip: 'Community Announcements',
                  onPressed: widget.onOpenAnnouncements,
                  icon: const Icon(Icons.campaign_outlined),
                ),
              if (unread > 0)
                TextButton(
                  onPressed: service.markAllAsRead,
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  // Filter chips header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.borderLight,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FilterChip(
                            label: 'All',
                            selected: _filter == _NotifFilter.all,
                            onTap: () =>
                                setState(() => _filter = _NotifFilter.all),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: unread > 0 ? 'Unread ($unread)' : 'Unread',
                            selected: _filter == _NotifFilter.unread,
                            onTap: () =>
                                setState(() => _filter = _NotifFilter.unread),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Announcements',
                            selected: _filter == _NotifFilter.announcements,
                            onTap: () => setState(
                              () => _filter = _NotifFilter.announcements,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Updates',
                            selected: _filter == _NotifFilter.updates,
                            onTap: () =>
                                setState(() => _filter = _NotifFilter.updates),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Notification list
                  Expanded(
                    child: visible.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              EmptyStateView(
                                icon: Icons.notifications_none_rounded,
                                title: 'No notifications here',
                                message:
                                    'You are all caught up on campaign announcements and updates.',
                                actionLabel: _filter == _NotifFilter.all
                                    ? null
                                    : 'Show All',
                                onAction: _filter == _NotifFilter.all
                                    ? null
                                    : () => setState(
                                          () => _filter = _NotifFilter.all,
                                        ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = visible[index];
                              return Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => service.dismiss(item.id),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorLight,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.white,
                                  ),
                                ),
                                child: _NotificationCard(
                                  notification: item,
                                  onTap: () {
                                    service.markAsRead(item.id);
                                    final cid = item.campaignId;
                                    if (cid != null &&
                                        widget.onOpenCampaign != null) {
                                      widget.onOpenCampaign!(cid);
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  (IconData icon, Color fg, Color bg) _styleFor(NotificationType type) =>
      switch (type) {
        NotificationType.announcement => (
            Icons.campaign_rounded,
            AppColors.primary,
            AppColors.mintTint,
          ),
        NotificationType.update => (
            Icons.info_outline_rounded,
            AppColors.warningFg,
            AppColors.warningBg,
          ),
        NotificationType.reminder => (
            Icons.schedule_rounded,
            AppColors.tealAccent,
            const Color(0xFFCCFBF1),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final unread = !notification.isRead;
    final (icon, fg, bg) = _styleFor(notification.type);

    return Card(
      color: unread
          ? (isDark ? const Color(0xFF173023) : AppColors.mintSurface)
          : (isDark ? AppColors.darkCard : AppColors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: unread
              ? AppColors.softMint
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: fg, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            notification.type.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          notification.timeLabel,
                          style: TextStyle(fontSize: 12, color: secondary),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 6),
                          const CircleAvatar(
                            radius: 4,
                            backgroundColor: AppColors.emerald,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: secondary,
                      ),
                    ),
                    if (notification.campaignId != null) ...[
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View campaign',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? AppColors.primary
          : (isDark ? AppColors.darkCard : AppColors.white),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : AppColors.borderLight),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected
                  ? AppColors.white
                  : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.primaryDark),
            ),
          ),
        ),
      ),
    );
  }
}
