import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/notification_model.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../widgets/app_state_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentViewModel viewModel = context.watch<StudentViewModel>();
    final List<NotificationModel> notifications = viewModel.notifications;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: <Widget>[
          if (viewModel.unreadNotificationCount > 0)
            TextButton(
              onPressed: () =>
                  context.read<StudentViewModel>().markAllNotificationsRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: notifications.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: AppStateCard.empty(
                    title: 'No notifications',
                    message:
                        'You are all caught up. New updates will appear here.',
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(24),
                itemCount: notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int index) {
                  final NotificationModel notification = notifications[index];
                  final ColorScheme colors = Theme.of(context).colorScheme;
                  return Card(
                    color: notification.isRead
                        ? null
                        : colors.secondaryContainer,
                    margin: const EdgeInsets.only(bottom: 0),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: notification.isRead
                          ? null
                          : () => context
                                .read<StudentViewModel>()
                                .markNotificationRead(notification.id),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            CircleAvatar(
                              backgroundColor: notification.isRead
                                  ? colors.surfaceContainerHighest
                                  : colors.primary,
                              foregroundColor: notification.isRead
                                  ? colors.onSurfaceVariant
                                  : colors.onPrimary,
                              child: Icon(
                                notification.isRead
                                    ? Icons.notifications_none_outlined
                                    : Icons.notifications_active_outlined,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          notification.title,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                      ),
                                      if (!notification.isRead)
                                        Chip(
                                          label: const Text('New'),
                                          visualDensity: VisualDensity.compact,
                                          backgroundColor:
                                              colors.primaryContainer,
                                          labelStyle: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color:
                                                    colors.onPrimaryContainer,
                                                fontWeight: FontWeight.w700,
                                              ),
                                          side: BorderSide.none,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(notification.message),
                                  const SizedBox(height: 8),
                                  Text(
                                    _timeLabel(notification.createdAt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _timeLabel(DateTime date) {
    final Duration elapsed = DateTime.now().difference(date);
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m ago';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h ago';
    return '${elapsed.inDays}d ago';
  }
}
