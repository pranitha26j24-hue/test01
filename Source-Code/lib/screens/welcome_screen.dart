import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/notilingo_logo.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = state.currentLanguage;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const NotilingoLogo(size: 40, showWordmark: true),
                  ActionChip(
                    avatar: const Icon(Icons.language_rounded, size: 17, color: AppTheme.brandBlue),
                    label: Text(lang.nativeName),
                    onPressed: () async {
                      final picked = await showLanguagePickerSheet(
                        context,
                        currentCode: lang.code,
                        title: 'Choose Your Language',
                      );
                      if (picked != null) {
                        await state.setLanguage(picked);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.brandBlue, Color(0xFF0E7A6D), AppTheme.brandGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Community Notices & Classes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Understand your neighbourhood in your own language.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1.18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Read and hear civic notices translated across English, Tamil, Hindi, Malayalam, Telugu, Kannada, Bengali & Marathi—and book local skill classes in one tap.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 14.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _FeatureTile(
                icon: Icons.translate_rounded,
                color: AppTheme.brandBlue,
                title: 'Instant Notice Translation',
                subtitle: 'Convert health, education, job & civic notices into 8 regional languages.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.record_voice_over_rounded,
                color: AppTheme.brandGreen,
                title: 'Voice Input & Read-Aloud',
                subtitle: 'Listen to translated notices aloud and translate spoken questions.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.groups_rounded,
                color: Color(0xFF0E7490),
                title: 'Neighbourhood Class Booking',
                subtitle: 'Browse computer, language, cooking, arts, music, dance & skill classes.',
              ),
              const SizedBox(height: 12),
              const _FeatureTile(
                icon: Icons.forum_rounded,
                color: Color(0xFFB45309),
                title: 'Community Discussions & Alerts',
                subtitle: 'Stay updated with urgent alerts and discuss local updates with neighbours.',
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Get Started'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.login_rounded),
                label: const Text('Login to Existing Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _FeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
