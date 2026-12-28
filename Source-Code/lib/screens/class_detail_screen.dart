import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'class_registration_screen.dart';

class ClassDetailScreen extends StatelessWidget {
  final CommunityClass communityClass;
  const ClassDetailScreen({super.key, required this.communityClass});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // Grab live copy from state so seat count updates immediately after booking.
    final liveClass = state.classes.firstWhere(
      (c) => c.id == communityClass.id,
      orElse: () => communityClass,
    );
    final isBooked = state.myRegistrations.any(
      (r) => r.classId == liveClass.id && r.status != 'Cancelled',
    );
    final lang = AppLanguage.byCode(liveClass.languageCode);

    return Scaffold(
      appBar: AppBar(title: const Text('Class Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.brandBlue, AppTheme.brandGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    liveClass.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  liveClass.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _Pill(
                      icon: Icons.payments_outlined,
                      label: liveClass.fee == 0
                          ? 'Free'
                          : '₹${liveClass.fee.toStringAsFixed(0)}',
                    ),
                    _Pill(icon: Icons.translate_rounded, label: lang.name),
                    _Pill(
                      icon: Icons.event_seat_rounded,
                      label: '${liveClass.availableSeats} / ${liveClass.totalSeats} seats',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About This Class',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    liveClass.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule_rounded, color: AppTheme.brandBlue),
                  title: const Text('Schedule', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${liveClass.schedule}\nStarts ${liveClass.startDate}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined, color: AppTheme.brandGreen),
                  title: const Text('Venue', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(liveClass.location),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.event_seat_outlined, color: AppTheme.brandBlue),
                  title: const Text(
                    'Available Seats',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    liveClass.availableSeats > 0
                        ? '${liveClass.availableSeats} open out of ${liveClass.totalSeats} total seats'
                        : 'Class is currently full — waitlist registration open',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppTheme.brandBlue.withValues(alpha: 0.14),
                    child: Text(
                      liveClass.instructorName.isNotEmpty
                          ? liveClass.instructorName[0].toUpperCase()
                          : 'I',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.brandBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Instructor',
                          style: TextStyle(fontSize: 12, color: AppTheme.brandGreen, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          liveClass.instructorName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          liveClass.instructorBio,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          liveClass.instructorContact,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.brandBlue,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: isBooked
              ? FilledButton.tonalIcon(
                  onPressed: null,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Already Registered'),
                )
              : FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ClassRegistrationScreen(communityClass: liveClass),
                      ),
                    );
                  },
                  icon: const Icon(Icons.how_to_reg_rounded),
                  label: Text(
                    liveClass.availableSeats > 0
                        ? 'Register & Book Seat'
                        : 'Join Waitlist',
                  ),
                ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
