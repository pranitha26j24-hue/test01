class AppLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String localeTag;

  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.localeTag,
  });

  static const List<AppLanguage> supported = [
    AppLanguage(code: 'en', name: 'English', nativeName: 'English', localeTag: 'en-IN'),
    AppLanguage(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்', localeTag: 'ta-IN'),
    AppLanguage(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी', localeTag: 'hi-IN'),
    AppLanguage(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം', localeTag: 'ml-IN'),
    AppLanguage(code: 'te', name: 'Telugu', nativeName: 'తెలుగు', localeTag: 'te-IN'),
    AppLanguage(code: 'kn', name: 'Kannada', nativeName: 'ಕನ್ನಡ', localeTag: 'kn-IN'),
    AppLanguage(code: 'bn', name: 'Bengali', nativeName: 'বাংলা', localeTag: 'bn-IN'),
    AppLanguage(code: 'mr', name: 'Marathi', nativeName: 'मराठी', localeTag: 'mr-IN'),
  ];

  static AppLanguage byCode(String code) {
    return supported.firstWhere(
      (l) => l.code == code,
      orElse: () => supported.first,
    );
  }
}

class NoticeCategories {
  static const List<String> all = [
    'Education',
    'Health',
    'Employment',
    'Events',
    'Government Announcements',
    'Community Activities',
  ];
}

class ClassCategories {
  static const List<String> all = [
    'Computer Training',
    'Language Learning',
    'Cooking',
    'Arts',
    'Music',
    'Dance',
    'Skill Development',
  ];
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final String preferredLanguage;
  final String role; // 'resident' | 'admin'
  final String createdAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    required this.preferredLanguage,
    required this.role,
    required this.createdAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? passwordHash,
    String? passwordSalt,
    String? preferredLanguage,
    String? role,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'preferred_language': preferredLanguage,
        'role': role,
        'created_at': createdAt,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        email: map['email']?.toString() ?? '',
        phone: map['phone']?.toString() ?? '',
        passwordHash: map['password_hash']?.toString() ?? '',
        passwordSalt: map['password_salt']?.toString() ?? '',
        preferredLanguage: map['preferred_language']?.toString() ?? 'en',
        role: map['role']?.toString() ?? 'resident',
        createdAt: map['created_at']?.toString() ?? '',
      );
}

class CommunityNotice {
  final String id;
  final String title;
  final String body;
  final String category;
  final String sourceLanguage;
  final String location;
  final String authorName;
  final String createdAt; // ISO yyyy-MM-dd
  final bool isUrgent;
  final String attachmentType; // 'text' | 'image' | 'pdf'
  final String? attachmentName;
  final String? attachmentPath;
  final int? attachmentSize;

  const CommunityNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.sourceLanguage,
    required this.location,
    required this.authorName,
    required this.createdAt,
    this.isUrgent = false,
    this.attachmentType = 'text',
    this.attachmentName,
    this.attachmentPath,
    this.attachmentSize,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category,
        'source_language': sourceLanguage,
        'location': location,
        'author_name': authorName,
        'created_at': createdAt,
        'is_urgent': isUrgent ? 1 : 0,
        'attachment_type': attachmentType,
        'attachment_name': attachmentName,
        'attachment_path': attachmentPath,
        'attachment_size': attachmentSize,
      };

  factory CommunityNotice.fromMap(Map<String, Object?> map) => CommunityNotice(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        category: map['category']?.toString() ?? 'Community Activities',
        sourceLanguage: map['source_language']?.toString() ?? 'en',
        location: map['location']?.toString() ?? '',
        authorName: map['author_name']?.toString() ?? 'Community Admin',
        createdAt: map['created_at']?.toString() ?? '',
        isUrgent: (map['is_urgent'] == 1 || map['is_urgent'] == true),
        attachmentType: map['attachment_type']?.toString() ?? 'text',
        attachmentName: map['attachment_name']?.toString(),
        attachmentPath: map['attachment_path']?.toString(),
        attachmentSize: (map['attachment_size'] is num)
            ? (map['attachment_size'] as num).toInt()
            : null,
      );
}

class NoticeTranslation {
  final String id;
  final String noticeId;
  final String languageCode;
  final String translatedTitle;
  final String translatedBody;
  final bool verifiedByAdmin;
  final String updatedAt;

  const NoticeTranslation({
    required this.id,
    required this.noticeId,
    required this.languageCode,
    required this.translatedTitle,
    required this.translatedBody,
    this.verifiedByAdmin = false,
    required this.updatedAt,
  });

  NoticeTranslation copyWith({
    String? translatedTitle,
    String? translatedBody,
    bool? verifiedByAdmin,
    String? updatedAt,
  }) {
    return NoticeTranslation(
      id: id,
      noticeId: noticeId,
      languageCode: languageCode,
      translatedTitle: translatedTitle ?? this.translatedTitle,
      translatedBody: translatedBody ?? this.translatedBody,
      verifiedByAdmin: verifiedByAdmin ?? this.verifiedByAdmin,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'notice_id': noticeId,
        'language_code': languageCode,
        'translated_title': translatedTitle,
        'translated_body': translatedBody,
        'verified_by_admin': verifiedByAdmin ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory NoticeTranslation.fromMap(Map<String, Object?> map) => NoticeTranslation(
        id: map['id']?.toString() ?? '',
        noticeId: map['notice_id']?.toString() ?? '',
        languageCode: map['language_code']?.toString() ?? 'en',
        translatedTitle: map['translated_title']?.toString() ?? '',
        translatedBody: map['translated_body']?.toString() ?? '',
        verifiedByAdmin:
            (map['verified_by_admin'] == 1 || map['verified_by_admin'] == true),
        updatedAt: map['updated_at']?.toString() ?? '',
      );
}

class CommunityClass {
  final String id;
  final String title;
  final String description;
  final String category;
  final String instructorName;
  final String instructorBio;
  final String instructorContact;
  final String location;
  final String languageCode;
  final double fee;
  final String schedule;
  final String startDate; // ISO yyyy-MM-dd
  final int totalSeats;
  final int availableSeats;

  const CommunityClass({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.instructorName,
    required this.instructorBio,
    required this.instructorContact,
    required this.location,
    required this.languageCode,
    required this.fee,
    required this.schedule,
    required this.startDate,
    required this.totalSeats,
    required this.availableSeats,
  });

  CommunityClass copyWith({
    String? title,
    String? description,
    String? category,
    String? instructorName,
    String? instructorBio,
    String? instructorContact,
    String? location,
    String? languageCode,
    double? fee,
    String? schedule,
    String? startDate,
    int? totalSeats,
    int? availableSeats,
  }) {
    return CommunityClass(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      instructorName: instructorName ?? this.instructorName,
      instructorBio: instructorBio ?? this.instructorBio,
      instructorContact: instructorContact ?? this.instructorContact,
      location: location ?? this.location,
      languageCode: languageCode ?? this.languageCode,
      fee: fee ?? this.fee,
      schedule: schedule ?? this.schedule,
      startDate: startDate ?? this.startDate,
      totalSeats: totalSeats ?? this.totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'instructor_name': instructorName,
        'instructor_bio': instructorBio,
        'instructor_contact': instructorContact,
        'location': location,
        'language_code': languageCode,
        'fee': fee,
        'schedule': schedule,
        'start_date': startDate,
        'total_seats': totalSeats,
        'available_seats': availableSeats,
      };

  factory CommunityClass.fromMap(Map<String, Object?> map) => CommunityClass(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        category: map['category']?.toString() ?? 'Skill Development',
        instructorName: map['instructor_name']?.toString() ?? '',
        instructorBio: map['instructor_bio']?.toString() ?? '',
        instructorContact: map['instructor_contact']?.toString() ?? '',
        location: map['location']?.toString() ?? '',
        languageCode: map['language_code']?.toString() ?? 'en',
        fee: (map['fee'] is num) ? (map['fee'] as num).toDouble() : 0.0,
        schedule: map['schedule']?.toString() ?? '',
        startDate: map['start_date']?.toString() ?? '',
        totalSeats:
            (map['total_seats'] is num) ? (map['total_seats'] as num).toInt() : 20,
        availableSeats: (map['available_seats'] is num)
            ? (map['available_seats'] as num).toInt()
            : 20,
      );
}

class ClassRegistration {
  final String id;
  final String userId;
  final String classId;
  final String classTitle;
  final String studentName;
  final String contactPhone;
  final String contactEmail;
  final String notes;
  final String registrationDate;
  final String status; // 'Confirmed' | 'Attended' | 'Cancelled' | 'Waitlisted'
  final String activityLog;

  const ClassRegistration({
    required this.id,
    required this.userId,
    required this.classId,
    required this.classTitle,
    required this.studentName,
    required this.contactPhone,
    required this.contactEmail,
    this.notes = '',
    required this.registrationDate,
    required this.status,
    this.activityLog = '',
  });

  ClassRegistration copyWith({String? status, String? activityLog}) {
    return ClassRegistration(
      id: id,
      userId: userId,
      classId: classId,
      classTitle: classTitle,
      studentName: studentName,
      contactPhone: contactPhone,
      contactEmail: contactEmail,
      notes: notes,
      registrationDate: registrationDate,
      status: status ?? this.status,
      activityLog: activityLog ?? this.activityLog,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'class_id': classId,
        'class_title': classTitle,
        'student_name': studentName,
        'contact_phone': contactPhone,
        'contact_email': contactEmail,
        'notes': notes,
        'registration_date': registrationDate,
        'status': status,
        'activity_log': activityLog,
      };

  factory ClassRegistration.fromMap(Map<String, Object?> map) => ClassRegistration(
        id: map['id']?.toString() ?? '',
        userId: map['user_id']?.toString() ?? '',
        classId: map['class_id']?.toString() ?? '',
        classTitle: map['class_title']?.toString() ?? '',
        studentName: map['student_name']?.toString() ?? '',
        contactPhone: map['contact_phone']?.toString() ?? '',
        contactEmail: map['contact_email']?.toString() ?? '',
        notes: map['notes']?.toString() ?? '',
        registrationDate: map['registration_date']?.toString() ?? '',
        status: map['status']?.toString() ?? 'Confirmed',
        activityLog: map['activity_log']?.toString() ?? '',
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // 'notice' | 'registration' | 'class' | 'schedule'
  final String createdAt;
  final bool isRead;
  final String? targetId;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.targetId,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        targetId: targetId,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type,
        'created_at': createdAt,
        'is_read': isRead ? 1 : 0,
        'target_id': targetId,
      };

  factory AppNotification.fromMap(Map<String, Object?> map) => AppNotification(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        type: map['type']?.toString() ?? 'notice',
        createdAt: map['created_at']?.toString() ?? '',
        isRead: (map['is_read'] == 1 || map['is_read'] == true),
        targetId: map['target_id']?.toString(),
      );
}

class DiscussionPost {
  final String id;
  final String authorId;
  final String authorName;
  final String topic;
  final String title;
  final String body;
  final int likes;
  final bool likedByMe;
  final String createdAt;

  const DiscussionPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.topic,
    required this.title,
    required this.body,
    this.likes = 0,
    this.likedByMe = false,
    required this.createdAt,
  });

  DiscussionPost copyWith({int? likes, bool? likedByMe}) => DiscussionPost(
        id: id,
        authorId: authorId,
        authorName: authorName,
        topic: topic,
        title: title,
        body: body,
        likes: likes ?? this.likes,
        likedByMe: likedByMe ?? this.likedByMe,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'author_id': authorId,
        'author_name': authorName,
        'topic': topic,
        'title': title,
        'body': body,
        'likes': likes,
        'liked_by_me': likedByMe ? 1 : 0,
        'created_at': createdAt,
      };

  factory DiscussionPost.fromMap(Map<String, Object?> map) => DiscussionPost(
        id: map['id']?.toString() ?? '',
        authorId: map['author_id']?.toString() ?? '',
        authorName: map['author_name']?.toString() ?? '',
        topic: map['topic']?.toString() ?? 'General',
        title: map['title']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        likes: (map['likes'] is num) ? (map['likes'] as num).toInt() : 0,
        likedByMe: (map['liked_by_me'] == 1 || map['liked_by_me'] == true),
        createdAt: map['created_at']?.toString() ?? '',
      );
}

class DiscussionReply {
  final String id;
  final String discussionId;
  final String authorName;
  final String body;
  final String createdAt;

  const DiscussionReply({
    required this.id,
    required this.discussionId,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'discussion_id': discussionId,
        'author_name': authorName,
        'body': body,
        'created_at': createdAt,
      };

  factory DiscussionReply.fromMap(Map<String, Object?> map) => DiscussionReply(
        id: map['id']?.toString() ?? '',
        discussionId: map['discussion_id']?.toString() ?? '',
        authorName: map['author_name']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        createdAt: map['created_at']?.toString() ?? '',
      );
}

class PickedAttachment {
  final String name;
  final String path;
  final String mime;
  final int size;

  const PickedAttachment({
    required this.name,
    required this.path,
    required this.mime,
    required this.size,
  });

  bool get isImage => mime.startsWith('image/');
  bool get isPdf =>
      mime == 'application/pdf' || name.toLowerCase().endsWith('.pdf');
}
