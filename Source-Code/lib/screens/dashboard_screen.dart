import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/notilingo_logo.dart';
import 'admin_dashboard_screen.dart';
import 'class_detail_screen.dart';
import 'notice_detail_screen.dart';
import 'notifications_screen.dart';
import 'registration_history_screen.dart';
import 'upload_notice_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final firstName = (user?.name ?? 'Neighbour').split(' ').first;
    final lang = state.currentLanguage;
    final urgentNotices = state.notices.where((n) => n.isUrgent).toList();
    final recentNotices = state.notices.take(3).toList();
    final upcomingClasses = state.classes.take(3).toList();
    final unread = state.unreadNotificationCount;

    return Scaffold(
      appBar: AppBar(
        title: const NotilingoLogo(size: 32, showWordmark: true),
        actions: [
          IconButton(
            tooltip: 'Change language',
            onPressed: () async {
              final picked = await showLanguagePickerSheet(
                context,
                currentCode: lang.code,
                title: 'Translate Notices To',
              );
              if (picked != null) await state.setLanguage(picked);
            },
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Hero greeting card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.brandBlue, Color(0xFF0E7A6D), AppTheme.brandGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hello, $firstName',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        lang.nativeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${state.notices.length} active notices • ${state.classes.length} community classes • ${state.myRegistrations.length} bookings',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _HeroStat(
                        label: 'Urgent',
                        value: '${urgentNotices.length}',
                        icon: Icons.priority_high_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeroStat(
                        label: 'Unread',
                        value: '$unread',
                        icon: Icons.notifications_active_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeroStat(
                        label: 'My Classes',
                        value: '${state.myRegistrations.length}',
                        icon: Icons.event_available_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick-access buttons
          const SectionHeader(title: 'Quick Access'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
            children: [
              _QuickAction(
                icon: Icons.translate_rounded,
                label: 'Translate',
                color: AppTheme.brandBlue,
                onTap: () => onNavigateTab(1),
              ),
              _QuickAction(
                icon: Icons.school_rounded,
                label: 'Book Class',
                color: AppTheme.brandGreen,
                onTap: () => onNavigateTab(2),
              ),
              _QuickAction(
                icon: Icons.history_rounded,
                label: 'My History',
                color: const Color(0xFF0E7490),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegistrationHistoryScreen()),
                  );
                },
              ),
              _QuickAction(
                icon: state.isAdmin
                    ? Icons.admin_panel_settings_rounded
                    : Icons.upload_file_rounded,
                label: state.isAdmin ? 'Admin' : 'Voice Help',
                color: const Color(0xFFB45309),
                onTap: () {
                  if (state.isAdmin) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                    );
                  } else if (recentNotices.isNotEmpty) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NoticeDetailScreen(
                          notice: recentNotices.first,
                          openVoiceTranslator: true,
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),

          if (state.isAdmin) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UploadNoticeScreen()),
                );
              },
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text('Admin: Upload Notice (Text / Image / PDF)'),
            ),
          ],

          // Urgent announcements
          if (urgentNotices.isNotEmpty) ...[
            const SizedBox(height: 22),
            const SectionHeader(title: 'Priority Announcements'),
            const SizedBox(height: 8),
            ...urgentNotices.take(2).map((n) {
              final tr = state.getCachedTranslation(n.id, lang.code);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: AppTheme.dangerRed.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark ? 0.14 : 0.06,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.dangerRed.withValues(alpha: 0.16),
                      child: const Icon(Icons.campaign_rounded, color: AppTheme.dangerRed),
                    ),
                    title: Text(
                      tr?.translatedTitle ?? n.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${n.location} • ${n.createdAt}'),
                    trailing: const StatusChip(status: 'Urgent'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => NoticeDetailScreen(notice: n)),
                      );
                    },
                  ),
                ),
              );
            }),
          ],

          // Recent community notices
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Community Notices',
            actionLabel: 'View all',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          ...recentNotices.map((n) {
            final tr = state.getCachedTranslation(n.id, lang.code);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => NoticeDetailScreen(notice: n)),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: CategoryBadge(label: n.category, compact: true)),
                            Text(
                              n.createdAt,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr?.translatedTitle ?? n.title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr?.translatedBody ?? n.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                n.location,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            if (tr != null)
                              Text(
                                '${lang.name} ready',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.brandGreen,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),

          // Upcoming classes
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Upcoming Classes',
            actionLabel: 'Browse all',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 162,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: upcomingClasses.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final c = upcomingClasses[i];
                return SizedBox(
                  width: 248,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClassDetailScreen(communityClass: c),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CategoryBadge(label: c.category, compact: true),
                            const SizedBox(height: 8),
                            Text(
                              c.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                            ),
                            const Spacer(),
                            Text(
                              c.schedule,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c.fee == 0 ? 'Free' : '₹${c.fee.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.brandGreen,
                                  ),
                                ),
                                Text(
                                  '${c.availableSeats} seats left',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.brandBlue,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeroStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
