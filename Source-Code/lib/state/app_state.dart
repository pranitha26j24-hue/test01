import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/database_service.dart';
import '../services/platform_bridge.dart';
import '../services/security_service.dart';
import '../services/translation_service.dart';

class AppState extends ChangeNotifier {
  final DatabaseService db;

  AppState({DatabaseService? database}) : db = database ?? DatabaseService();

  bool _initialized = false;
  bool get initialized => _initialized;

  bool get isSqliteActive => db.isSqliteActive;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  String _selectedLanguage = 'en';
  String get selectedLanguage => _selectedLanguage;
  AppLanguage get currentLanguage => AppLanguage.byCode(_selectedLanguage);

  UserProfile? _currentUser;
  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  List<UserProfile> _users = [];
  List<CommunityNotice> _notices = [];
  List<NoticeTranslation> _translations = [];
  List<CommunityClass> _classes = [];
  List<ClassRegistration> _registrations = [];
  List<AppNotification> _notifications = [];
  List<DiscussionPost> _discussions = [];
  List<DiscussionReply> _replies = [];

  List<UserProfile> get users => List.unmodifiable(_users);
  List<CommunityNotice> get notices => List.unmodifiable(_notices);
  List<NoticeTranslation> get translations => List.unmodifiable(_translations);
  List<CommunityClass> get classes => List.unmodifiable(_classes);
  List<ClassRegistration> get registrations => List.unmodifiable(_registrations);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<DiscussionPost> get discussions => List.unmodifiable(_discussions);

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  List<ClassRegistration> get myRegistrations {
    final uid = _currentUser?.id;
    if (uid == null) return const [];
    return _registrations.where((r) => r.userId == uid).toList();
  }

  List<DiscussionReply> repliesFor(String discussionId) =>
      _replies.where((r) => r.discussionId == discussionId).toList();

  List<String> get availableLocations {
    final set = <String>{};
    for (final n in _notices) {
      if (n.location.trim().isNotEmpty) set.add(n.location.trim());
    }
    for (final c in _classes) {
      if (c.location.trim().isNotEmpty) set.add(c.location.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  Future<void> initialize() async {
    await db.init();
    final savedLang = await db.getSetting('preferred_language');
    if (savedLang != null && savedLang.isNotEmpty) {
      _selectedLanguage = savedLang;
    }
    final savedTheme = await db.getSetting('theme_mode');
    if (savedTheme == 'dark') _themeMode = ThemeMode.dark;

    await _reloadAll();

    final sessionUserId = await db.getSetting('session_user_id');
    if (sessionUserId != null && sessionUserId.isNotEmpty) {
      final user = await db.getUserById(sessionUserId);
      if (user != null) {
        _currentUser = user;
        _selectedLanguage = user.preferredLanguage;
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _reloadAll() async {
    _users = await db.getUsers();
    _notices = await db.getNotices();
    _translations = await db.getTranslations();
    _classes = await db.getClasses();
    _registrations = await db.getRegistrations();
    _notifications = await db.getNotifications();
    _discussions = await db.getDiscussions();
    _replies = await db.getReplies();
  }

  // --- Preferences ---

  Future<void> setLanguage(String code) async {
    _selectedLanguage = code;
    await db.setSetting('preferred_language', code);
    if (_currentUser != null) {
      final updated = _currentUser!.copyWith(preferredLanguage: code);
      _currentUser = updated;
      await db.saveUser(updated);
      _users = await db.getUsers();
    }
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await db.setSetting('theme_mode', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  // --- Auth & Security ---

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String preferredLanguage,
    String role = 'resident',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await db.getUserByEmail(normalizedEmail);
    if (existing != null) {
      return 'An account with this email already exists.';
    }

    final salt = SecurityService.generateSalt();
    final hash = SecurityService.hashPassword(password, salt);
    final user = UserProfile(
      id: SecurityService.generateId('usr'),
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      passwordHash: hash,
      passwordSalt: salt,
      preferredLanguage: preferredLanguage,
      role: role,
      createdAt: _today(),
    );

    await db.saveUser(user);
    _currentUser = user;
    _selectedLanguage = preferredLanguage;
    await db.setSetting('session_user_id', user.id);
    await db.setSetting('preferred_language', preferredLanguage);
    _users = await db.getUsers();

    await addNotification(
      title: 'Welcome to Notilingo, ${user.name.split(' ').first}!',
      body: 'Your preferred language is set to ${AppLanguage.byCode(preferredLanguage).name}. Explore notices and community classes now.',
      type: 'notice',
      sendSystemAlert: false,
    );

    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final user = await db.getUserByEmail(email);
    if (user == null) {
      return 'No account found for that email address.';
    }
    final valid = SecurityService.verifyPassword(
      password,
      user.passwordSalt,
      user.passwordHash,
    );
    if (!valid) {
      return 'Incorrect password. Please try again.';
    }
    _currentUser = user;
    _selectedLanguage = user.preferredLanguage;
    await db.setSetting('session_user_id', rememberMe ? user.id : null);
    await db.setSetting('preferred_language', user.preferredLanguage);
    notifyListeners();
    return null;
  }

  Future<bool> emailExists(String email) async {
    return (await db.getUserByEmail(email)) != null;
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final user = await db.getUserByEmail(email);
    if (user == null) {
      return 'Account not found.';
    }
    final salt = SecurityService.generateSalt();
    final hash = SecurityService.hashPassword(newPassword, salt);
    final updated = user.copyWith(passwordSalt: salt, passwordHash: hash);
    await db.saveUser(updated);
    _users = await db.getUsers();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    await db.setSetting('session_user_id', null);
    notifyListeners();
  }

  // --- Notices & Translations ---

  NoticeTranslation? getCachedTranslation(String noticeId, String langCode) {
    for (final t in _translations) {
      if (t.noticeId == noticeId && t.languageCode == langCode) return t;
    }
    return null;
  }

  Future<NoticeTranslation> translateNotice(
    CommunityNotice notice,
    String targetLangCode,
  ) async {
    final cached = getCachedTranslation(notice.id, targetLangCode);
    if (cached != null) return cached;

    final generated = TranslationService.generateTranslation(
      notice: notice,
      targetLanguageCode: targetLangCode,
    );
    await db.saveTranslation(generated);
    _translations = await db.getTranslations();
    notifyListeners();
    return generated;
  }

  Future<void> saveCustomTranslation({
    required CommunityNotice notice,
    required String languageCode,
    required String title,
    required String body,
    bool verified = false,
  }) async {
    final translation = NoticeTranslation(
      id: '${notice.id}_$languageCode',
      noticeId: notice.id,
      languageCode: languageCode,
      translatedTitle: title.trim(),
      translatedBody: body.trim(),
      verifiedByAdmin: verified || isAdmin,
      updatedAt: _today(),
    );
    await db.saveTranslation(translation);
    _translations = await db.getTranslations();
    notifyListeners();
  }

  Future<void> addNotice({
    required String title,
    required String body,
    required String category,
    required String sourceLanguage,
    required String location,
    bool isUrgent = false,
    String attachmentType = 'text',
    PickedAttachment? attachment,
    bool autoTranslate = true,
  }) async {
    final notice = CommunityNotice(
      id: SecurityService.generateId('nt'),
      title: title.trim(),
      body: body.trim(),
      category: category,
      sourceLanguage: sourceLanguage,
      location: location.trim(),
      authorName: _currentUser?.name ?? 'Community Admin',
      createdAt: _today(),
      isUrgent: isUrgent,
      attachmentType: attachmentType,
      attachmentName: attachment?.name,
      attachmentPath: attachment?.path,
      attachmentSize: attachment?.size,
    );
    await db.saveNotice(notice);
    _notices = await db.getNotices();

    if (autoTranslate) {
      for (final lang in ['ta', 'hi', 'ml', 'te']) {
        if (lang != sourceLanguage) {
          final tr = TranslationService.generateTranslation(
            notice: notice,
            targetLanguageCode: lang,
          );
          await db.saveTranslation(tr);
        }
      }
      _translations = await db.getTranslations();
    }

    await addNotification(
      title: isUrgent ? 'Urgent Notice: ${notice.title}' : 'New Notice: ${notice.title}',
      body: '${notice.category} • ${notice.location}. Open Notilingo to read or translate.',
      type: 'notice',
      targetId: notice.id,
      sendSystemAlert: true,
    );
    notifyListeners();
  }

  Future<void> deleteNotice(String noticeId) async {
    await db.deleteNotice(noticeId);
    _notices = await db.getNotices();
    _translations = await db.getTranslations();
    notifyListeners();
  }

  // --- Classes & Registrations ---

  Future<void> saveClass(CommunityClass item, {bool notifyScheduleChange = false}) async {
    await db.saveClass(item);
    _classes = await db.getClasses();
    if (notifyScheduleChange) {
      await addNotification(
        title: 'Schedule Update: ${item.title}',
        body: 'Updated schedule: ${item.schedule} at ${item.location}.',
        type: 'schedule',
        targetId: item.id,
        sendSystemAlert: true,
      );
    }
    notifyListeners();
  }

  Future<void> deleteClass(String classId) async {
    await db.deleteClass(classId);
    _classes = await db.getClasses();
    notifyListeners();
  }

  Future<String?> registerForClass({
    required CommunityClass communityClass,
    required String studentName,
    required String contactPhone,
    required String contactEmail,
    required String registrationDate,
    String notes = '',
  }) async {
    final user = _currentUser;
    if (user == null) return 'Please sign in to register for classes.';

    final alreadyRegistered = _registrations.any(
      (r) =>
          r.userId == user.id &&
          r.classId == communityClass.id &&
          r.status != 'Cancelled',
    );
    if (alreadyRegistered) {
      return 'You are already registered for this class.';
    }

    final status = communityClass.availableSeats > 0 ? 'Confirmed' : 'Waitlisted';
    final reg = ClassRegistration(
      id: SecurityService.generateId('reg'),
      userId: user.id,
      classId: communityClass.id,
      classTitle: communityClass.title,
      studentName: studentName.trim(),
      contactPhone: contactPhone.trim(),
      contactEmail: contactEmail.trim(),
      notes: notes.trim(),
      registrationDate: registrationDate,
      status: status,
      activityLog: 'Registered on $registrationDate • Status: $status',
    );
    await db.saveRegistration(reg);

    if (communityClass.availableSeats > 0) {
      final updatedClass = communityClass.copyWith(
        availableSeats: communityClass.availableSeats - 1,
      );
      await db.saveClass(updatedClass);
    }

    _registrations = await db.getRegistrations();
    _classes = await db.getClasses();

    await addNotification(
      title: status == 'Confirmed'
          ? 'Class Booking Confirmed'
          : 'Added to Waitlist',
      body: '${communityClass.title} (${communityClass.schedule}) — $status.',
      type: 'registration',
      targetId: communityClass.id,
      sendSystemAlert: true,
    );

    notifyListeners();
    return null;
  }

  Future<void> updateRegistrationStatus(
    ClassRegistration reg,
    String newStatus,
  ) async {
    final previous = reg.status;
    final log = '${reg.activityLog} • Marked $newStatus on ${_today()}';
    await db.saveRegistration(reg.copyWith(status: newStatus, activityLog: log));

    // Free seat if cancelling a previously confirmed booking
    if (previous == 'Confirmed' && newStatus == 'Cancelled') {
      final idx = _classes.indexWhere((c) => c.id == reg.classId);
      if (idx >= 0) {
        final cls = _classes[idx];
        final restored = (cls.availableSeats + 1).clamp(0, cls.totalSeats);
        await db.saveClass(cls.copyWith(availableSeats: restored));
      }
    }

    _registrations = await db.getRegistrations();
    _classes = await db.getClasses();
    notifyListeners();
  }

  // --- Notifications ---

  Future<void> addNotification({
    required String title,
    required String body,
    required String type,
    String? targetId,
    bool sendSystemAlert = false,
  }) async {
    final now = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final n = AppNotification(
      id: SecurityService.generateId('nf'),
      title: title,
      body: body,
      type: type,
      createdAt: now,
      isRead: false,
      targetId: targetId,
    );
    await db.saveNotification(n);
    _notifications = await db.getNotifications();
    if (sendSystemAlert) {
      await PlatformBridge.showLocalNotification(title, body);
    }
    notifyListeners();
  }

  Future<void> markNotificationRead(AppNotification n) async {
    if (n.isRead) return;
    await db.saveNotification(n.copyWith(isRead: true));
    _notifications = await db.getNotifications();
    notifyListeners();
  }

  Future<void> markAllRead() async {
    await db.markAllNotificationsRead();
    _notifications = await db.getNotifications();
    notifyListeners();
  }

  // --- Community Discussions ---

  Future<void> addDiscussion({
    required String topic,
    required String title,
    required String body,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    final post = DiscussionPost(
      id: SecurityService.generateId('dsc'),
      authorId: user.id,
      authorName: user.name,
      topic: topic,
      title: title.trim(),
      body: body.trim(),
      createdAt: _today(),
    );
    await db.saveDiscussion(post);
    _discussions = await db.getDiscussions();
    notifyListeners();
  }

  Future<void> toggleDiscussionLike(DiscussionPost post) async {
    final liked = !post.likedByMe;
    final updated = post.copyWith(
      likedByMe: liked,
      likes: (post.likes + (liked ? 1 : -1)).clamp(0, 99999),
    );
    await db.saveDiscussion(updated);
    _discussions = await db.getDiscussions();
    notifyListeners();
  }

  Future<void> addReply({
    required String discussionId,
    required String body,
  }) async {
    final user = _currentUser;
    if (user == null || body.trim().isEmpty) return;
    final reply = DiscussionReply(
      id: SecurityService.generateId('rep'),
      discussionId: discussionId,
      authorName: user.name,
      body: body.trim(),
      createdAt: _today(),
    );
    await db.saveReply(reply);
    _replies = await db.getReplies();
    notifyListeners();
  }

  // --- Admin user management ---

  Future<void> toggleUserRole(UserProfile user) async {
    if (user.id == _currentUser?.id) return;
    final nextRole = user.isAdmin ? 'resident' : 'admin';
    await db.saveUser(user.copyWith(role: nextRole));
    _users = await db.getUsers();
    notifyListeners();
  }

  Future<void> deleteUser(UserProfile user) async {
    if (user.id == _currentUser?.id) return;
    await db.deleteUser(user.id);
    _users = await db.getUsers();
    notifyListeners();
  }

  String _today() => DateFormat('yyyy-MM-dd').format(DateTime.now());
}
