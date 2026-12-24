import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/common.dart';

class NotificationsScreen extends StatelessWidget {
  final AppState state;
  const NotificationsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Text('${state.unreadCount} غير مقروء',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(
                onPressed:
                    state.unreadCount == 0 ? null : state.markAllNotificationsRead,
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('تعليم الكل كمقروء'),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.notifications.isEmpty
              ? const EmptyState('لا توجد إشعارات', icon: Icons.notifications_none)
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final n = state.notifications[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          n.isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active,
                          color: n.isRead
                              ? Theme.of(context).colorScheme.outline
                              : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(n.title,
                            style: TextStyle(
                                fontWeight:
                                    n.isRead ? FontWeight.w500 : FontWeight.w800)),
                        subtitle: Text('${n.body}\n${n.timeText}'),
                        isThreeLine: true,
                        onTap: n.isRead
                            ? null
                            : () => state.markNotificationRead(n.id!),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
