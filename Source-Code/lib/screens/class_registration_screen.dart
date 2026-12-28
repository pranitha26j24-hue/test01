import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/security_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'registration_history_screen.dart';

class ClassRegistrationScreen extends StatefulWidget {
  final CommunityClass communityClass;
  const ClassRegistrationScreen({super.key, required this.communityClass});

  @override
  State<ClassRegistrationScreen> createState() => _ClassRegistrationScreenState();
}

class _ClassRegistrationScreenState extends State<ClassRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _regDate = DateTime.now();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().currentUser;
    if (user != null) {
      _studentCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
      _emailCtrl.text = user.email;
    }
  }

  @override
  void dispose() {
    _studentCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final err = await context.read<AppState>().registerForClass(
          communityClass: widget.communityClass,
          studentName: _studentCtrl.text,
          contactPhone: _phoneCtrl.text,
          contactEmail: _emailCtrl.text,
          registrationDate: DateFormat('yyyy-MM-dd').format(_regDate),
          notes: _notesCtrl.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppTheme.dangerRed),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Registration saved! Confirmation notification sent.'),
        backgroundColor: AppTheme.brandGreen,
      ),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegistrationHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.communityClass;
    final dateText = DateFormat('yyyy-MM-dd').format(_regDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Class Registration')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              color: AppTheme.brandBlueSoft.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark ? 0.14 : 1,
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text('${c.schedule} • ${c.location}'),
                    const SizedBox(height: 4),
                    Text(
                      'Fee: ${c.fee == 0 ? "Free" : "₹${c.fee.toStringAsFixed(0)}"}  •  Seats open: ${c.availableSeats}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brandGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _studentCtrl,
              decoration: const InputDecoration(
                labelText: 'Student Name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter the student name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact Mobile Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: SecurityService.validatePhone,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Contact Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: SecurityService.validateEmail,
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _regDate,
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setState(() => _regDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Registration Date',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                child: Text(dateText),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesCtrl,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Accessibility / Learning Notes (Optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text(
                _submitting
                    ? 'Confirming…'
                    : (c.availableSeats > 0 ? 'Confirm Booking' : 'Join Waitlist'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
