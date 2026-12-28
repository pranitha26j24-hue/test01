import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/security_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'upload_notice_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const EmptyState(
          icon: Icons.lock_rounded,
          title: 'Admin Access Required',
          subtitle: 'Sign in with a Community Admin account to manage Notilingo.',
        ),
      );
    }

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Notices'),
              Tab(text: 'Translations'),
              Tab(text: 'Classes'),
              Tab(text: 'Users & Bookings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(state: state),
            _NoticesAdminTab(state: state),
            _TranslationsAdminTab(state: state),
            _ClassesAdminTab(state: state),
            _UsersBookingsTab(state: state),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final AppState state;
  const _OverviewTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _MetricCard(
              title: 'Users',
              value: '${state.users.length}',
              icon: Icons.people_rounded,
              color: AppTheme.brandBlue,
            ),
            _MetricCard(
              title: 'Notices',
              value: '${state.notices.length}',
              icon: Icons.campaign_rounded,
              color: AppTheme.brandGreen,
            ),
            _MetricCard(
              title: 'Translations',
              value: '${state.translations.length}',
              icon: Icons.translate_rounded,
              color: const Color(0xFF0E7490),
            ),
            _MetricCard(
              title: 'Registrations',
              value: '${state.registrations.length}',
              icon: Icons.event_available_rounded,
              color: AppTheme.warningAmber,
            ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UploadNoticeScreen()),
            );
          },
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text('Upload New Notice (Text / Image / PDF)'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _openAddClassSheet(context, state),
          icon: const Icon(Icons.add_box_outlined),
          label: const Text('Create Neighbourhood Class'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            await state.addNotification(
              title: 'Community Broadcast',
              body: 'Check the latest translated notices and open class seats in Notilingo.',
              type: 'notice',
              sendSystemAlert: true,
            );
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Broadcast notification sent to residents.')),
            );
          },
          icon: const Icon(Icons.notifications_active_outlined),
          label: const Text('Send Broadcast Notification'),
        ),
      ],
    );
  }
}

class _NoticesAdminTab extends StatelessWidget {
  final AppState state;
  const _NoticesAdminTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.notices.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UploadNoticeScreen()),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Upload Notice'),
          );
        }
        final n = state.notices[i - 1];
        return Card(
          child: ListTile(
            title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${n.category} • ${n.location} • ${n.attachmentType.toUpperCase()}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed),
              onPressed: () => state.deleteNotice(n.id),
            ),
          ),
        );
      },
    );
  }
}

class _TranslationsAdminTab extends StatelessWidget {
  final AppState state;
  const _TranslationsAdminTab({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.translations.isEmpty) {
      return const EmptyState(
        icon: Icons.translate_rounded,
        title: 'No translations cached yet',
        subtitle: 'Open a notice in another language to generate translations.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.translations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final t = state.translations[i];
        final lang = AppLanguage.byCode(t.languageCode);
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.brandBlueSoft,
              child: Text(
                lang.code.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.brandBlue,
                ),
              ),
            ),
            title: Text(
              t.translatedTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${lang.name} • Updated ${t.updatedAt}'),
            trailing: t.verifiedByAdmin
                ? const StatusChip(status: 'Verified')
                : TextButton(
                    onPressed: () {
                      final notice = state.notices.firstWhere(
                        (n) => n.id == t.noticeId,
                        orElse: () => state.notices.first,
                      );
                      state.saveCustomTranslation(
                        notice: notice,
                        languageCode: t.languageCode,
                        title: t.translatedTitle,
                        body: t.translatedBody,
                        verified: true,
                      );
                    },
                    child: const Text('Verify'),
                  ),
          ),
        );
      },
    );
  }
}

class _ClassesAdminTab extends StatelessWidget {
  final AppState state;
  const _ClassesAdminTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.classes.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return FilledButton.icon(
            onPressed: () => _openAddClassSheet(context, state),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add New Class'),
          );
        }
        final c = state.classes[i - 1];
        return Card(
          child: ListTile(
            title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${c.category} • ${c.availableSeats}/${c.totalSeats} seats • ${c.schedule}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Notify schedule update',
                  icon: const Icon(Icons.update_rounded, color: AppTheme.brandBlue),
                  onPressed: () => state.saveClass(c, notifyScheduleChange: true),
                ),
                IconButton(
                  tooltip: 'Delete class',
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.dangerRed),
                  onPressed: () => state.deleteClass(c.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UsersBookingsTab extends StatelessWidget {
  final AppState state;
  const _UsersBookingsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(title: 'Registered Users'),
        const SizedBox(height: 8),
        ...state.users.map((u) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${u.email} • ${AppLanguage.byCode(u.preferredLanguage).name}'),
                  trailing: u.id == state.currentUser?.id
                      ? const StatusChip(status: 'You')
                      : TextButton(
                          onPressed: () => state.toggleUserRole(u),
                          child: Text(u.isAdmin ? 'Make Resident' : 'Make Admin'),
                        ),
                ),
              ),
            )),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Class Registrations'),
        const SizedBox(height: 8),
        ...state.registrations.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(
                    '${r.studentName} → ${r.classTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${r.contactPhone} • ${r.registrationDate}'),
                  trailing: PopupMenuButton<String>(
                    initialValue: r.status,
                    onSelected: (status) => state.updateRegistrationStatus(r, status),
                    child: StatusChip(status: r.status),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'Confirmed', child: Text('Confirmed')),
                      PopupMenuItem(value: 'Attended', child: Text('Attended')),
                      PopupMenuItem(value: 'Waitlisted', child: Text('Waitlisted')),
                      PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color),
                Text(
                  value,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
            const Spacer(),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

Future<void> _openAddClassSheet(BuildContext context, AppState state) async {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final instructorCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final scheduleCtrl = TextEditingController(text: 'Saturday • 10:00 AM – 12:00 PM');
  final feeCtrl = TextEditingController(text: '0');
  final seatsCtrl = TextEditingController(text: '20');
  var category = ClassCategories.all.first;
  var langCode = 'en';

  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModal) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create Neighbourhood Class',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Class Title')),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ClassCategories.all
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => category = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(controller: instructorCtrl, decoration: const InputDecoration(labelText: 'Instructor Name')),
              const SizedBox(height: 10),
              TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
              const SizedBox(height: 10),
              TextField(controller: scheduleCtrl, decoration: const InputDecoration(labelText: 'Schedule')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Fee (₹)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: seatsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Total Seats'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: langCode,
                decoration: const InputDecoration(labelText: 'Teaching Language'),
                items: AppLanguage.supported
                    .map((l) => DropdownMenuItem(value: l.code, child: Text(l.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => langCode = v);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty || instructorCtrl.text.trim().isEmpty) return;
                  Navigator.of(ctx).pop(true);
                },
                child: const Text('Save Class'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  if (ok == true) {
    final totalSeats = int.tryParse(seatsCtrl.text.trim()) ?? 20;
    final fee = double.tryParse(feeCtrl.text.trim()) ?? 0;
    final item = CommunityClass(
      id: SecurityService.generateId('cls'),
      title: titleCtrl.text.trim(),
      description: descCtrl.text.trim().isEmpty
          ? 'Community-led workshop for neighbourhood learners.'
          : descCtrl.text.trim(),
      category: category,
      instructorName: instructorCtrl.text.trim(),
      instructorBio: 'Community volunteer instructor.',
      instructorContact: 'admin@notilingo.org',
      location: locationCtrl.text.trim().isEmpty ? 'Community Hall' : locationCtrl.text.trim(),
      languageCode: langCode,
      fee: fee,
      schedule: scheduleCtrl.text.trim(),
      startDate: DateTime.now().add(const Duration(days: 7)).toIso8601String().substring(0, 10),
      totalSeats: totalSeats,
      availableSeats: totalSeats,
    );
    await state.saveClass(item, notifyScheduleChange: true);
  }

  titleCtrl.dispose();
  descCtrl.dispose();
  instructorCtrl.dispose();
  locationCtrl.dispose();
  scheduleCtrl.dispose();
  feeCtrl.dispose();
  seatsCtrl.dispose();
}
