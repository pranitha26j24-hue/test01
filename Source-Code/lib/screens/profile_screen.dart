import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/platform_bridge.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'admin_dashboard_screen.dart';
import 'notifications_screen.dart';
import 'registration_history_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final lang = state.currentLanguage;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.brandBlue,
                    child: Text(
                      (user?.name.isNotEmpty ?? false)
                          ? user!.name[0].toUpperCase()
                          : 'N',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Guest',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        Text(user?.email ?? '', style: Theme.of(context).textTheme.bodySmall),
                        Text(user?.phone ?? '', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        StatusChip(
                          status: state.isAdmin ? 'Community Admin' : 'Resident',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_rounded, color: AppTheme.brandBlue),
                  title: const Text('Preferred Language'),
                  subtitle: Text('${lang.nativeName} (${lang.name})'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showLanguagePickerSheet(
                      context,
                      currentCode: lang.code,
                    );
                    if (picked != null) await state.setLanguage(picked);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined, color: AppTheme.brandBlue),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark themes'),
                  value: state.themeMode == ThemeMode.dark,
                  onChanged: (_) => state.toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.volume_up_rounded, color: AppTheme.brandGreen),
                  title: const Text('Test Voice Read-Aloud'),
                  subtitle: Text('Plays greeting in ${lang.name}'),
                  onTap: () async {
                    final res = await PlatformBridge.speakText(
                      'Welcome to Notilingo. Community notices are now ready in ${lang.name}.',
                      lang.localeTag,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.history_rounded, color: AppTheme.brandGreen),
                  title: const Text('Registration History'),
                  subtitle: Text('${state.myRegistrations.length} class booking(s)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegistrationHistoryScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined, color: AppTheme.brandBlue),
                  title: const Text('Notifications'),
                  subtitle: Text('${state.unreadNotificationCount} unread alert(s)'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    );
                  },
                ),
                if (state.isAdmin) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppTheme.warningAmber,
                    ),
                    title: const Text('Admin Dashboard'),
                    subtitle: const Text('Manage users, notices, translations & classes'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage_rounded, color: Color(0xFF0E7490)),
              title: const Text('Database & Security'),
              subtitle: Text(
                '${state.isSqliteActive ? "SQLite (notilingo.db)" : "Local session store"} • Salted SHA-256 auth • v1.0.0',
              ),
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.dangerRed,
              side: const BorderSide(color: AppTheme.dangerRed),
            ),
            onPressed: () async {
              await state.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
