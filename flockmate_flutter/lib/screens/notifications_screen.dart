import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding:
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppTheme.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        const Text(
                          'Notifications',
                          style: TextStyle(
                            fontFamily: AppTheme.fontName,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.white,
                          ),
                        ),
                        if (np.unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.highlight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${np.unreadCount}',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.nearlyBlack,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (np.unreadCount > 0)
                    TextButton(
                      onPressed: np.markAllAsRead,
                      child: const Text(
                        'Mark All',
                        style: TextStyle(
                          fontFamily: AppTheme.fontName,
                          color: AppTheme.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (np.notifications.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_outlined,
                          color: AppTheme.white, size: 20),
                      tooltip: 'Clear all',
                      onPressed: () => _confirmClear(context, np),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // List
            Expanded(
              child: np.notifications.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: np.notifications.length,
                      itemBuilder: (_, i) => _NotificationCard(
                        notification: np.notifications[i],
                        onRead: () =>
                            np.markAsRead(np.notifications[i].id),
                        onDelete: () =>
                            np.delete(np.notifications[i].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_rounded,
                size: 72,
                color: AppTheme.gray.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            const Text(
              'No Notifications',
              style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.nearlyBlack,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "You're all caught up!\nCheck back later for updates.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontName,
                fontSize: 14,
                color: AppTheme.gray,
              ),
            ),
          ],
        ),
      );

  void _confirmClear(BuildContext context, NotificationProvider np) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear All',
            style: TextStyle(fontFamily: AppTheme.fontName)),
        content: const Text(
            'Are you sure you want to delete all notifications?',
            style: TextStyle(fontFamily: AppTheme.fontName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    color: AppTheme.gray)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error),
            onPressed: () {
              np.clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear All',
                style: TextStyle(fontFamily: AppTheme.fontName)),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onRead;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onRead,
    required this.onDelete,
  });

  Color _typeColor() {
    switch (notification.type) {
      case NotificationType.success:
        return AppTheme.success;
      case NotificationType.warning:
        return AppTheme.warning;
      case NotificationType.error:
        return AppTheme.error;
      default:
        return AppTheme.info;
    }
  }

  IconData _typeIcon() {
    switch (notification.type) {
      case NotificationType.success:
        return Icons.check_circle_outline_rounded;
      case NotificationType.warning:
        return Icons.warning_amber_rounded;
      case NotificationType.error:
        return Icons.error_outline_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  IconData _categoryIcon() {
    switch (notification.category) {
      case NotificationCategory.cycle:
        return Icons.layers_outlined;
      case NotificationCategory.supply:
        return Icons.local_shipping_outlined;
      case NotificationCategory.harvest:
        return Icons.scale_outlined;
      case NotificationCategory.performance:
        return Icons.trending_up_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  String _timeAgo() {
    final diff = DateTime.now().difference(notification.timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor();
    final isUnread = !notification.read;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;

    return GestureDetector(
      onTap: isUnread ? onRead : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: isUnread
              ? Border(
                  left: BorderSide(color: AppTheme.primary, width: 3))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type icon circle
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(_typeIcon(), color: color, size: 20),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontSize: 14,
                              fontWeight: isUnread
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ),
                        Icon(_categoryIcon(),
                            size: 14, color: AppTheme.gray),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontName,
                        fontSize: 12,
                        color: AppTheme.gray,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _timeAgo(),
                          style: const TextStyle(
                            fontFamily: AppTheme.fontName,
                            fontSize: 11,
                            color: AppTheme.gray,
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Delete button
              GestureDetector(
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded,
                      size: 16, color: AppTheme.gray),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
