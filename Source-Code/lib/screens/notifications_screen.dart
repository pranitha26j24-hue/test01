import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  IconData _iconFor(String type) {
    switch (type) {
      case 'registration':
        return Icons.how_to_reg_rounded;
      case 'class':
        return Icons.school_rounded;
      case 'schedule':
        return Icons.update_rounded;
      default:
        return Icons.campaign_rounded;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'registration':
        return AppTheme.brandGreen;
      case 'schedule':
        return AppTheme.warningAmber;
      case 'class':
        return const Color(0xFF0E7490);
      default:
        return AppTheme.brandBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = _unreadOnly
        ? state.notifications.where((n) => !n.isRead).toList()
        : state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadNotificationCount > 0)
            TextButton(
              onPressed: () => state.markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: !_unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = false),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Unread (${state.unreadNotificationCount})'),
                  selected: _unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'All caught up',
                    subtitle: 'New notices, booking confirmations, and schedule changes appear here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final n = items[i];
                      final color = _colorFor(n.type);
                      return Card(
                        color: n.isRead
                            ? null
                            : AppTheme.brandBlueSoft.withValues(
                                alpha: Theme.of(context).brightness == Brightness.dark
                                    ? 0.16
                                    : 0.75,
                              ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.16),
                            child: Icon(_iconFor(n.type), color: color),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (!n.isRead)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.brandBlue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.body),
                                const SizedBox(height: 6),
                                Text(
                                  n.createdAt,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          onTap: () => state.markNotificationRead(n),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
