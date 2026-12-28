import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notilingo/main.dart';
import 'package:notilingo/services/security_service.dart';
import 'package:notilingo/services/translation_service.dart';
import 'package:notilingo/state/app_state.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.notilingo.notilingo/db'),
      (call) async => false,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.notilingo.notilingo/notifications'),
      (call) async => false,
    );
  });
  group('SecurityService', () {
    test('hashes and verifies password with salt', () {
      final salt = SecurityService.generateSalt();
      final hash = SecurityService.hashPassword('Notilingo123', salt);
      expect(hash, isNot('Notilingo123'));
      expect(SecurityService.verifyPassword('Notilingo123', salt, hash), isTrue);
      expect(SecurityService.verifyPassword('WrongPass1', salt, hash), isFalse);
    });

    test('validates email, phone, and password rules', () {
      expect(SecurityService.validateEmail('bad-email'), isNotNull);
      expect(SecurityService.validateEmail('user@notilingo.org'), isNull);
      expect(SecurityService.validatePhone('12345'), isNotNull);
      expect(SecurityService.validatePhone('+91 98401 44556'), isNull);
      expect(SecurityService.validatePassword('abc'), isNotNull);
      expect(SecurityService.validatePassword('abcdef'), isNotNull);
      expect(SecurityService.validatePassword('Pass123'), isNull);
    });
  });

  group('TranslationService', () {
    test('translates community notice phrases into Tamil and Hindi', () {
      final ta = TranslationService.translateText('Free health camp on Sunday', 'ta');
      expect(ta, contains('இலவசம்'));
      expect(ta, contains('மருத்துவ முகாம்'));

      final hi = TranslationService.translateText('Free health camp on Sunday', 'hi');
      expect(hi, contains('निःशुल्क'));
      expect(hi, contains('स्वास्थ्य शिविर'));
    });

    test('keeps English input unchanged', () {
      expect(
        TranslationService.translateText('Community notice', 'en'),
        'Community notice',
      );
    });
  });

  group('AppState workflows', () {
    test('register, login, book class, cancel booking updates seats', () async {
      final state = AppState();
      await state.initialize();

      final regErr = await state.register(
        name: 'Anu Raman',
        email: 'anu@example.com',
        phone: '+91 90000 12345',
        password: 'Password1',
        preferredLanguage: 'ta',
      );
      expect(regErr, isNull);
      expect(state.isLoggedIn, isTrue);
      expect(state.selectedLanguage, 'ta');

      // Duplicate registration rejected
      final dupErr = await state.register(
        name: 'Anu Two',
        email: 'anu@example.com',
        phone: '+91 90000 12345',
        password: 'Password1',
        preferredLanguage: 'hi',
      );
      expect(dupErr, isNotNull);

      final cls = state.classes.first;
      final seatsBefore = cls.availableSeats;
      final bookErr = await state.registerForClass(
        communityClass: cls,
        studentName: 'Anu Raman',
        contactPhone: '+91 90000 12345',
        contactEmail: 'anu@example.com',
        registrationDate: '2026-12-25',
      );
      expect(bookErr, isNull);

      final clsAfterBook = state.classes.firstWhere((c) => c.id == cls.id);
      expect(clsAfterBook.availableSeats, seatsBefore - 1);

      // Cancel frees the seat back up
      final booking = state.myRegistrations.first;
      await state.updateRegistrationStatus(booking, 'Cancelled');
      final clsAfterCancel = state.classes.firstWhere((c) => c.id == cls.id);
      expect(clsAfterCancel.availableSeats, seatsBefore);
    });

    test('admin login unlocks notice creation and notification dispatch', () async {
      final state = AppState();
      await state.initialize();

      final err = await state.login(
        email: 'admin@notilingo.org',
        password: 'Admin@123',
      );
      expect(err, isNull);
      expect(state.isAdmin, isTrue);

      final beforeCount = state.notices.length;
      final notifBefore = state.notifications.length;
      await state.addNotice(
        title: 'Vaccination Drive Reminder',
        body: 'Free vaccination camp this Monday morning at Community Hall.',
        category: 'Health',
        sourceLanguage: 'en',
        location: 'Community Hall',
        isUrgent: true,
      );
      expect(state.notices.length, beforeCount + 1);
      expect(state.notifications.length, notifBefore + 1);
    });
  });

  testWidgets('Splash navigates to Welcome screen with Notilingo actions', (tester) async {
    final state = AppState();
    await state.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const NotilingoApp(splashDelay: Duration(milliseconds: 50)),
      ),
    );
    expect(find.text('Notilingo'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Login to Existing Account'), findsOneWidget);
  });
}
