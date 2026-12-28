import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class RegistrationHistoryScreen extends StatelessWidget {
  const RegistrationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final regs = state.myRegistrations;
    final confirmedCount = regs.where((r) => r.status == 'Confirmed').length;
    final attendedCount = regs.where((r) => r.status == 'Attended').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Registration History')),
      body: regs.isEmpty
          ? const EmptyState(
              icon: Icons.history_edu_rounded,
              title: 'No class registrations yet',
              subtitle: 'Book a neighbourhood class to see your bookings and learning history here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        label: 'Confirmed',
                        value: '$confirmedCount',
                        color: AppTheme.brandGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryBox(
                        label: 'Attended',
                        value: '$attendedCount',
                        color: AppTheme.brandBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryBox(
                        label: 'Total',
                        value: '${regs.length}',
                        color: const Color(0xFF0E7490),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Your Bookings & Activity'),
                const SizedBox(height: 8),
                ...regs.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    r.classTitle,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                StatusChip(status: r.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Student: ${r.studentName} • ${r.contactPhone}'),
                            Text(
                              'Registered on ${r.registrationDate}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (r.notes.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Note: ${r.notes}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                r.activityLog.isNotEmpty
                                    ? r.activityLog
                                    : 'Registered on ${r.registrationDate}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            if (r.status == 'Confirmed' || r.status == 'Waitlisted') ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    await state.updateRegistrationStatus(r, 'Cancelled');
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Registration cancelled; seat freed.'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.cancel_outlined, color: AppTheme.dangerRed),
                                  label: const Text(
                                    'Cancel Booking',
                                    style: TextStyle(color: AppTheme.dangerRed),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
