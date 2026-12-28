import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const NotilingoApp(),
    ),
  );
}

class NotilingoApp extends StatelessWidget {
  final Duration splashDelay;
  const NotilingoApp({
    super.key,
    this.splashDelay = const Duration(milliseconds: 1400),
  });

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppState>().themeMode;
    return MaterialApp(
      title: 'Notilingo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: SplashScreen(delay: splashDelay),
    );
  }
}
