import '../models/models.dart';
import 'platform_bridge.dart';
import 'seed_data.dart';

/// Persistence layer backed by native Android SQLite (`notilingo.db`) via
/// `PlatformBridge`, with an automatic in-memory fallback for web and tests.
class DatabaseService {
  bool _useSqlite = false;

  // In-memory store (used on Web / Widget tests / fallback).
  final List<UserProfile> _users = [];
  final List<CommunityNotice> _notices = [];
  final List<NoticeTranslation> _translations = [];
  final List<CommunityClass> _classes = [];
  final List<ClassRegistration> _registrations = [];
  final List<AppNotification> _notifications = [];
  final List<DiscussionPost> _discussions = [];
  final List<DiscussionReply> _replies = [];
  final Map<String, String> _kv = {};

  bool get isSqliteActive => _useSqlite;

  Future<void> init() async {
    _useSqlite = await PlatformBridge.dbInit();
    if (_useSqlite) {
      final existingUsers = await PlatformBridge.dbQuery('SELECT COUNT(*) AS cnt FROM users');
      final count = (existingUsers.isNotEmpty && existingUsers.first['cnt'] is num)
          ? (existingUsers.first['cnt'] as num).toInt()
          : 0;
      if (count == 0) {
        await _seedSqlite();
      }
    } else if (_users.isEmpty) {
      _seedMemory();
    }
  }

  Future<void> _seedSqlite() async {
    for (final u in SeedData.users()) {
      await PlatformBridge.dbInsert('users', u.toMap());
    }
    for (final n in SeedData.notices()) {
      await PlatformBridge.dbInsert('notices', n.toMap());
    }
    for (final t in SeedData.translations()) {
      await PlatformBridge.dbInsert('translations', t.toMap());
    }
    for (final c in SeedData.classes()) {
      await PlatformBridge.dbInsert('classes', c.toMap());
    }
    for (final r in SeedData.registrations()) {
      await PlatformBridge.dbInsert('registrations', r.toMap());
    }
    for (final nf in SeedData.notifications()) {
      await PlatformBridge.dbInsert('notifications', nf.toMap());
    }
    for (final d in SeedData.discussions()) {
      await PlatformBridge.dbInsert('discussions', d.toMap());
    }
    for (final rep in SeedData.replies()) {
      await PlatformBridge.dbInsert('discussion_replies', rep.toMap());
    }
  }

  void _seedMemory() {
    _users.addAll(SeedData.users());
    _notices.addAll(SeedData.notices());
    _translations.addAll(SeedData.translations());
    _classes.addAll(SeedData.classes());
    _registrations.addAll(SeedData.registrations());
    _notifications.addAll(SeedData.notifications());
    _discussions.addAll(SeedData.discussions());
    _replies.addAll(SeedData.replies());
  }

  // --- Key-Value preferences ---

  Future<String?> getSetting(String key) async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT value FROM kv_store WHERE key = ? LIMIT 1',
        [key],
      );
      if (rows.isEmpty) return null;
      return rows.first['value']?.toString();
    }
    return _kv[key];
  }

  Future<void> setSetting(String key, String? value) async {
    if (_useSqlite) {
      if (value == null) {
        await PlatformBridge.dbDelete('kv_store', where: 'key = ?', whereArgs: [key]);
      } else {
        await PlatformBridge.dbInsert('kv_store', {'key': key, 'value': value});
      }
      return;
    }
    if (value == null) {
      _kv.remove(key);
    } else {
      _kv[key] = value;
    }
  }

  // --- Users ---

  Future<List<UserProfile>> getUsers() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery('SELECT * FROM users ORDER BY created_at DESC');
      return rows.map(UserProfile.fromMap).toList();
    }
    return List.of(_users);
  }

  Future<UserProfile?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM users WHERE LOWER(email) = ? LIMIT 1',
        [normalized],
      );
      if (rows.isEmpty) return null;
      return UserProfile.fromMap(rows.first);
    }
    for (final u in _users) {
      if (u.email.toLowerCase() == normalized) return u;
    }
    return null;
  }

  Future<UserProfile?> getUserById(String id) async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM users WHERE id = ? LIMIT 1',
        [id],
      );
      if (rows.isEmpty) return null;
      return UserProfile.fromMap(rows.first);
    }
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<void> saveUser(UserProfile user) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('users', user.toMap());
      return;
    }
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      _users[idx] = user;
    } else {
      _users.add(user);
    }
  }

  Future<void> deleteUser(String id) async {
    if (_useSqlite) {
      await PlatformBridge.dbDelete('users', where: 'id = ?', whereArgs: [id]);
      return;
    }
    _users.removeWhere((u) => u.id == id);
  }

  // --- Notices ---

  Future<List<CommunityNotice>> getNotices() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM notices ORDER BY is_urgent DESC, created_at DESC',
      );
      return rows.map(CommunityNotice.fromMap).toList();
    }
    final copy = List.of(_notices)
      ..sort((a, b) {
        if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return copy;
  }

  Future<void> saveNotice(CommunityNotice notice) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('notices', notice.toMap());
      return;
    }
    final idx = _notices.indexWhere((n) => n.id == notice.id);
    if (idx >= 0) {
      _notices[idx] = notice;
    } else {
      _notices.insert(0, notice);
    }
  }

  Future<void> deleteNotice(String id) async {
    if (_useSqlite) {
      await PlatformBridge.dbDelete('notices', where: 'id = ?', whereArgs: [id]);
      await PlatformBridge.dbDelete('translations', where: 'notice_id = ?', whereArgs: [id]);
      return;
    }
    _notices.removeWhere((n) => n.id == id);
    _translations.removeWhere((t) => t.noticeId == id);
  }

  // --- Translations ---

  Future<List<NoticeTranslation>> getTranslations() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery('SELECT * FROM translations ORDER BY updated_at DESC');
      return rows.map(NoticeTranslation.fromMap).toList();
    }
    return List.of(_translations);
  }

  Future<void> saveTranslation(NoticeTranslation t) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('translations', t.toMap());
      return;
    }
    final idx = _translations.indexWhere(
      (x) => x.noticeId == t.noticeId && x.languageCode == t.languageCode,
    );
    if (idx >= 0) {
      _translations[idx] = t;
    } else {
      _translations.insert(0, t);
    }
  }

  // --- Classes ---

  Future<List<CommunityClass>> getClasses() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery('SELECT * FROM classes ORDER BY start_date ASC');
      return rows.map(CommunityClass.fromMap).toList();
    }
    final copy = List.of(_classes)..sort((a, b) => a.startDate.compareTo(b.startDate));
    return copy;
  }

  Future<void> saveClass(CommunityClass item) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('classes', item.toMap());
      return;
    }
    final idx = _classes.indexWhere((c) => c.id == item.id);
    if (idx >= 0) {
      _classes[idx] = item;
    } else {
      _classes.add(item);
    }
  }

  Future<void> deleteClass(String id) async {
    if (_useSqlite) {
      await PlatformBridge.dbDelete('classes', where: 'id = ?', whereArgs: [id]);
      return;
    }
    _classes.removeWhere((c) => c.id == id);
  }

  // --- Registrations ---

  Future<List<ClassRegistration>> getRegistrations() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM registrations ORDER BY registration_date DESC',
      );
      return rows.map(ClassRegistration.fromMap).toList();
    }
    return List.of(_registrations)
      ..sort((a, b) => b.registrationDate.compareTo(a.registrationDate));
  }

  Future<void> saveRegistration(ClassRegistration reg) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('registrations', reg.toMap());
      return;
    }
    final idx = _registrations.indexWhere((r) => r.id == reg.id);
    if (idx >= 0) {
      _registrations[idx] = reg;
    } else {
      _registrations.insert(0, reg);
    }
  }

  // --- Notifications ---

  Future<List<AppNotification>> getNotifications() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM notifications ORDER BY created_at DESC',
      );
      return rows.map(AppNotification.fromMap).toList();
    }
    return List.of(_notifications)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveNotification(AppNotification n) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('notifications', n.toMap());
      return;
    }
    final idx = _notifications.indexWhere((x) => x.id == n.id);
    if (idx >= 0) {
      _notifications[idx] = n;
    } else {
      _notifications.insert(0, n);
    }
  }

  Future<void> markAllNotificationsRead() async {
    if (_useSqlite) {
      await PlatformBridge.dbUpdate('notifications', {'is_read': 1});
      return;
    }
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  // --- Discussions ---

  Future<List<DiscussionPost>> getDiscussions() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM discussions ORDER BY created_at DESC',
      );
      return rows.map(DiscussionPost.fromMap).toList();
    }
    return List.of(_discussions)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveDiscussion(DiscussionPost post) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('discussions', post.toMap());
      return;
    }
    final idx = _discussions.indexWhere((p) => p.id == post.id);
    if (idx >= 0) {
      _discussions[idx] = post;
    } else {
      _discussions.insert(0, post);
    }
  }

  Future<List<DiscussionReply>> getReplies() async {
    if (_useSqlite) {
      final rows = await PlatformBridge.dbQuery(
        'SELECT * FROM discussion_replies ORDER BY created_at ASC',
      );
      return rows.map(DiscussionReply.fromMap).toList();
    }
    return List.of(_replies);
  }

  Future<void> saveReply(DiscussionReply reply) async {
    if (_useSqlite) {
      await PlatformBridge.dbInsert('discussion_replies', reply.toMap());
      return;
    }
    _replies.add(reply);
  }
}
