import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Role { siswa, guru }
enum AccessibilityMode { visual, audioReadability }
enum ThemeVariant { modern, playful, corporate, futuristic }

class UserAccount {
  final String email;
  final String name;
  final String password; // demo only (not secure)
  final Role role;

  UserAccount({required this.email, required this.name, required this.password, required this.role});

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'password': password,
        'role': role.index,
      };

  static UserAccount fromJson(Map<String, dynamic> j) => UserAccount(
        email: (j['email'] ?? '') as String,
        name: (j['name'] ?? '') as String,
        password: (j['password'] ?? '') as String,
        role: Role.values[(j['role'] ?? 0) as int],
      );
}

class ClassRoom {
  final String id;
  final String title;
  final int totalMapel;
  final String teacherName;
  final String teacherEmail;
  final String code;
  final List<String> subjects; // derived from totalMapel (demo)
  final List<String> studentEmails;
  final DateTime createdAt;

  ClassRoom({
    required this.id,
    required this.title,
    required this.totalMapel,
    required this.teacherName,
    required this.teacherEmail,
    required this.code,
    required this.subjects,
    required this.studentEmails,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'totalMapel': totalMapel,
        'teacherName': teacherName,
        'teacherEmail': teacherEmail,
        'code': code,
        'subjects': subjects,
        'studentEmails': studentEmails,
        'createdAt': createdAt.toIso8601String(),
      };

  static ClassRoom fromJson(Map<String, dynamic> j) => ClassRoom(
        id: (j['id'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        totalMapel: (j['totalMapel'] ?? 0) as int,
        teacherName: (j['teacherName'] ?? '') as String,
        teacherEmail: (j['teacherEmail'] ?? '') as String,
        code: (j['code'] ?? '') as String,
        subjects: ((j['subjects'] ?? []) as List).map((e) => e.toString()).toList(),
        studentEmails: ((j['studentEmails'] ?? []) as List).map((e) => e.toString()).toList(),
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class ClassPost {
  final String id;
  final String classId;
  final String authorEmail;
  final String authorName;
  final String content;
  final bool isAnnouncement;
  final DateTime createdAt;

  ClassPost({
    required this.id,
    required this.classId,
    required this.authorEmail,
    required this.authorName,
    required this.content,
    required this.isAnnouncement,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'classId': classId,
        'authorEmail': authorEmail,
        'authorName': authorName,
        'content': content,
        'isAnnouncement': isAnnouncement,
        'createdAt': createdAt.toIso8601String(),
      };

  static ClassPost fromJson(Map<String, dynamic> j) => ClassPost(
        id: (j['id'] ?? '') as String,
        classId: (j['classId'] ?? '') as String,
        authorEmail: (j['authorEmail'] ?? '') as String,
        authorName: (j['authorName'] ?? '') as String,
        content: (j['content'] ?? '') as String,
        isAnnouncement: (j['isAnnouncement'] ?? false) as bool,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class Assignment {
  final String id;
  final String classId;
  final String title;
  final String description;
  final DateTime dueAt;
  final int points;

  Assignment({
    required this.id,
    required this.classId,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.points,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'classId': classId,
        'title': title,
        'description': description,
        'dueAt': dueAt.toIso8601String(),
        'points': points,
      };

  static Assignment fromJson(Map<String, dynamic> j) => Assignment(
        id: (j['id'] ?? '') as String,
        classId: (j['classId'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        dueAt: DateTime.tryParse((j['dueAt'] ?? '') as String) ?? DateTime.now().add(const Duration(days: 7)),
        points: (j['points'] ?? 100) as int,
      );
}

class Submission {
  final String id;
  final String assignmentId;
  final String classId;
  final String studentEmail;
  final String studentName;
  String content; // link/text (demo)
  final DateTime submittedAt;
  int? grade; // 0..points
  String? feedback;

  Submission({
    required this.id,
    required this.assignmentId,
    required this.classId,
    required this.studentEmail,
    required this.studentName,
    required this.content,
    required this.submittedAt,
    this.grade,
    this.feedback,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'assignmentId': assignmentId,
        'classId': classId,
        'studentEmail': studentEmail,
        'studentName': studentName,
        'content': content,
        'submittedAt': submittedAt.toIso8601String(),
        'grade': grade,
        'feedback': feedback,
      };

  static Submission fromJson(Map<String, dynamic> j) => Submission(
        id: (j['id'] ?? '') as String,
        assignmentId: (j['assignmentId'] ?? '') as String,
        classId: (j['classId'] ?? '') as String,
        studentEmail: (j['studentEmail'] ?? '') as String,
        studentName: (j['studentName'] ?? '') as String,
        content: (j['content'] ?? '') as String,
        submittedAt: DateTime.tryParse((j['submittedAt'] ?? '') as String) ?? DateTime.now(),
        grade: j['grade'] == null ? null : (j['grade'] as num).toInt(),
        feedback: j['feedback'] as String?,
      );
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime at;

  NotificationItem({required this.id, required this.title, required this.body, required this.at});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'body': body, 'at': at.toIso8601String()};
  static NotificationItem fromJson(Map<String, dynamic> j) => NotificationItem(
        id: (j['id'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        body: (j['body'] ?? '') as String,
        at: DateTime.tryParse((j['at'] ?? '') as String) ?? DateTime.now(),
      );
}

class MaterialItem {
  final String id;
  final String classId;
  final String title;
  final String subject; // Matematika/Bahasa/IPA/IPS/Umum
  final String type; // Slide/PDF/Video
  final int progress; // 0-100
  MaterialItem({
    required this.id,
    required this.classId,
    required this.title,
    required this.subject,
    required this.type,
    required this.progress,
  });

  Map<String, dynamic> toJson() => {'id': id, 'classId': classId, 'title': title, 'subject': subject, 'type': type, 'progress': progress};
  static MaterialItem fromJson(Map<String, dynamic> j) => MaterialItem(
        id: j['id'],
        classId: (j['classId'] ?? '') as String,
        title: j['title'],
        subject: j['subject'],
        type: j['type'],
        progress: j['progress'],
      );
}

class Biodata {
  String name = '';
  String email = '';
  String nisNim = '';
  String kelas = '';
  String sekolah = '';
  String phone = '';
  String birthDate = '';
  String address = '';
  String bio = '';
  String gender = '';

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'nisNim': nisNim,
        'kelas': kelas,
        'sekolah': sekolah,
        'phone': phone,
        'birthDate': birthDate,
        'address': address,
        'bio': bio,
        'gender': gender,
      };

  static Biodata fromJson(Map<String, dynamic> j) {
    final b = Biodata();
    b.name = (j['name'] ?? '') as String;
    b.email = (j['email'] ?? '') as String;
    b.nisNim = (j['nisNim'] ?? '') as String;
    b.kelas = (j['kelas'] ?? '') as String;
    b.sekolah = (j['sekolah'] ?? '') as String;
    b.phone = (j['phone'] ?? '') as String;
    b.birthDate = (j['birthDate'] ?? '') as String;
    b.address = (j['address'] ?? '') as String;
    b.bio = (j['bio'] ?? '') as String;
    b.gender = (j['gender'] ?? '') as String;
    return b;
  }
}

class AppState extends ChangeNotifier {
  static const _kPrefs = 'edusmart_state_v2_ultimate';

  // Bottom navigation index
  int tabIndex = 0;

  bool isLoggedIn = false;
  bool keepSignedIn = true;
  bool hasCompletedFirstLogin = false;

  Role role = Role.siswa;
  AccessibilityMode accMode = AccessibilityMode.visual;
  ThemeVariant themeVariant = ThemeVariant.modern;
  bool isDarkMode = false;

  // accounts (demo local auth)
  List<UserAccount> accounts = [];

  // notifications (instead of activity feed)
  List<NotificationItem> notifications = [];

  // kelas (classroom)
  List<ClassRoom> classes = [];
  List<ClassPost> posts = [];
  List<Assignment> assignments = [];
  List<Submission> submissions = [];
  List<MaterialItem> materials = [];

  // notes & discussions per material
  final Map<String, String> notesByMaterial = {};
  final Map<String, List<String>> discussionsByMaterial = {};

  // attendance demo (per-class simple)
  final Map<String, String> todayAttendanceCodeByClass = {};
  final Map<String, List<String>> attendanceHistoryByClass = {}; // classId -> logs

  // quiz demo (per-class)
  final Map<String, bool> quizActiveByClass = {};
  final Map<String, String> quizQuestionByClass = {};
  final Map<String, List<String>> quizOptionsByClass = {};
  final Map<String, int> quizCorrectIndexByClass = {};
  final Map<String, List<Map<String, dynamic>>> quizResultsByClass = {};

  Biodata biodata = Biodata();

  double get textScale {
    return accMode == AccessibilityMode.audioReadability ? 1.10 : 1.0;
  }

  List<ClassRoom> get myClasses {
    final email = biodata.email.trim();
    if (role == Role.guru) {
      return classes.where((c) => c.teacherEmail == email).toList();
    }
    return classes.where((c) => c.studentEmails.contains(email)).toList();
  }

  ClassRoom? findClassById(String id) {
    try {
      return classes.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  ClassRoom? findClassByCode(String code) {
    final cc = code.trim().toUpperCase();
    if (cc.isEmpty) return null;
    try {
      return classes.firstWhere((c) => c.code.toUpperCase() == cc);
    } catch (_) {
      return null;
    }
  }

  List<ClassPost> postsForClass(String classId) => posts.where((p) => p.classId == classId).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Assignment> assignmentsForClass(String classId) => assignments.where((a) => a.classId == classId).toList()
    ..sort((a, b) => b.dueAt.compareTo(a.dueAt));

  List<Submission> submissionsForAssignment(String assignmentId) => submissions.where((s) => s.assignmentId == assignmentId).toList()
    ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

  Submission? mySubmissionFor(String assignmentId) {
    final email = biodata.email.trim();
    try {
      return submissions.firstWhere((s) => s.assignmentId == assignmentId && s.studentEmail == email);
    } catch (_) {
      return null;
    }
  }

  List<MaterialItem> materialsForClass(String classId, {String? subject}) {
    final list = materials.where((m) => m.classId == classId).toList();
    if (subject == null) return list;
    return list.where((m) => m.subject == subject).toList();
  }

  Future<void> loadFromStorage() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kPrefs);
    if (raw == null) {
      _seedDemo();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      isLoggedIn = (j['isLoggedIn'] ?? false) as bool;
      keepSignedIn = (j['keepSignedIn'] ?? true) as bool;
      role = Role.values[(j['role'] ?? 0) as int];
      accMode = AccessibilityMode.values[(j['accMode'] ?? 0) as int];
      themeVariant = ThemeVariant.values[(j['themeVariant'] ?? 0) as int];
      isDarkMode = (j['isDarkMode'] ?? false) as bool;
      tabIndex = (j['tabIndex'] ?? 0) as int;
      hasCompletedFirstLogin = (j['hasCompletedFirstLogin'] ?? false) as bool;

      biodata = Biodata.fromJson((j['biodata'] ?? {}) as Map<String, dynamic>);

      accounts = ((j['accounts'] ?? []) as List).map((e) => UserAccount.fromJson(e as Map<String, dynamic>)).toList();
      notifications = ((j['notifications'] ?? []) as List).map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();

      classes = ((j['classes'] ?? []) as List).map((e) => ClassRoom.fromJson(e as Map<String, dynamic>)).toList();
      posts = ((j['posts'] ?? []) as List).map((e) => ClassPost.fromJson(e as Map<String, dynamic>)).toList();
      assignments = ((j['assignments'] ?? []) as List).map((e) => Assignment.fromJson(e as Map<String, dynamic>)).toList();
      submissions = ((j['submissions'] ?? []) as List).map((e) => Submission.fromJson(e as Map<String, dynamic>)).toList();
      materials = ((j['materials'] ?? []) as List).map((e) => MaterialItem.fromJson(e as Map<String, dynamic>)).toList();

      notesByMaterial.clear();
      notesByMaterial.addAll(((j['notesByMaterial'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v.toString())));
      discussionsByMaterial.clear();
      final dmap = (j['discussionsByMaterial'] ?? {}) as Map;
      for (final e in dmap.entries) {
        discussionsByMaterial[e.key.toString()] = (e.value as List).map((x) => x.toString()).toList();
      }

      // attendance
      todayAttendanceCodeByClass
        ..clear()
        ..addAll(((j['todayAttendanceCodeByClass'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v.toString())));
      attendanceHistoryByClass.clear();
      final ah = (j['attendanceHistoryByClass'] ?? {}) as Map;
      for (final e in ah.entries) {
        attendanceHistoryByClass[e.key.toString()] = (e.value as List).map((x) => x.toString()).toList();
      }

      // quiz
      quizActiveByClass
        ..clear()
        ..addAll(((j['quizActiveByClass'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v as bool)));
      quizQuestionByClass
        ..clear()
        ..addAll(((j['quizQuestionByClass'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v.toString())));
      quizOptionsByClass.clear();
      final qo = (j['quizOptionsByClass'] ?? {}) as Map;
      for (final e in qo.entries) {
        quizOptionsByClass[e.key.toString()] = (e.value as List).map((x) => x.toString()).toList();
      }
      quizCorrectIndexByClass
        ..clear()
        ..addAll(((j['quizCorrectIndexByClass'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())));
      quizResultsByClass.clear();
      final qr = (j['quizResultsByClass'] ?? {}) as Map;
      for (final e in qr.entries) {
        quizResultsByClass[e.key.toString()] = (e.value as List).map((x) => x as Map<String, dynamic>).toList();
      }
    } catch (_) {
      _seedDemo();
    }
  }

  Future<void> saveToStorage() async {
    final sp = await SharedPreferences.getInstance();
    final j = <String, dynamic>{
      'isLoggedIn': isLoggedIn,
      'keepSignedIn': keepSignedIn,
      'role': role.index,
      'accMode': accMode.index,
      'themeVariant': themeVariant.index,
      'isDarkMode': isDarkMode,
      'tabIndex': tabIndex,
      'biodata': biodata.toJson(),
      'accounts': accounts.map((e) => e.toJson()).toList(),
      'notifications': notifications.map((e) => e.toJson()).toList(),
      'classes': classes.map((e) => e.toJson()).toList(),
      'posts': posts.map((e) => e.toJson()).toList(),
      'assignments': assignments.map((e) => e.toJson()).toList(),
      'submissions': submissions.map((e) => e.toJson()).toList(),
      'materials': materials.map((e) => e.toJson()).toList(),
      'notesByMaterial': notesByMaterial,
      'discussionsByMaterial': discussionsByMaterial,
      'todayAttendanceCodeByClass': todayAttendanceCodeByClass,
      'attendanceHistoryByClass': attendanceHistoryByClass,
      'quizActiveByClass': quizActiveByClass,
      'quizQuestionByClass': quizQuestionByClass,
      'quizOptionsByClass': quizOptionsByClass,
      'quizCorrectIndexByClass': quizCorrectIndexByClass,
      'quizResultsByClass': quizResultsByClass,
    };
    await sp.setString(_kPrefs, jsonEncode(j));
  }

  // ===== Auth =====
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required Role role,
    required bool keepSignedIn,
    required AccessibilityMode accMode,
  }) async {
    final em = email.trim().toLowerCase();
    if (em.isEmpty || password.trim().isEmpty) {
      throw Exception('Email & password wajib diisi.');
    }
    if (accounts.any((a) => a.email.toLowerCase() == em)) {
      throw Exception('Email sudah terdaftar.');
    }
    accounts.add(UserAccount(email: em, name: name.trim().isEmpty ? em.split('@').first : name.trim(), password: password, role: role));
    await saveToStorage();
    await login(name: name, email: em, password: password, role: role, keepSignedIn: keepSignedIn, accMode: accMode);
  }

  Future<void> login({
    required String name,
    required String email,
    required String password,
    required Role role,
    required bool keepSignedIn,
    required AccessibilityMode accMode,
  }) async {
    final em = email.trim().toLowerCase();
    final acc = accounts.where((a) => a.email.toLowerCase() == em).toList();
    if (acc.isNotEmpty) {
      final a = acc.first;
      if (a.password != password) {
        throw Exception('Password salah.');
      }
      this.role = a.role;
      biodata.name = a.name;
      biodata.email = a.email;
    } else {
      // demo fallback: allow login without register (but persist as account)
      accounts.add(UserAccount(email: em, name: name.trim().isEmpty ? em.split('@').first : name.trim(), password: password, role: role));
      this.role = role;
      biodata.name = name.trim().isEmpty ? em.split('@').first : name.trim();
      biodata.email = em;
    }

    this.keepSignedIn = keepSignedIn;
    this.accMode = accMode;
    isLoggedIn = true;
    hasCompletedFirstLogin = true;

    _notify('Login berhasil', 'Selamat datang, ${biodata.name}');
    await saveToStorage();
    notifyListeners();
  }

  Future<void> logout() async {
    isLoggedIn = false;
    tabIndex = 0;
    if (!keepSignedIn) {
      biodata = Biodata();
    }
    await saveToStorage();
    notifyListeners();
  }

  // ===== Preferences / UI =====
  Future<void> setAccessibilityMode(AccessibilityMode mode) async {
    accMode = mode;
    await saveToStorage();
    notifyListeners();
  }

  Future<void> setThemeVariant(ThemeVariant v) async {
    themeVariant = v;
    await saveToStorage();
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    isDarkMode = v;
    await saveToStorage();
    notifyListeners();
  }

  Future<void> setTabIndex(int i) async {
    tabIndex = i;
    await saveToStorage();
    notifyListeners();
  }

  // ===== Classroom: Kelas =====
  Future<ClassRoom> createClass({required String title, required int totalMapel}) async {
    if (role != Role.guru) throw Exception('Hanya guru yang dapat membuat kelas.');
    final t = title.trim();
    if (t.isEmpty) throw Exception('Nama kelas wajib diisi.');
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final code = _randomCode();
    final subjects = _pickSubjects(totalMapel);

    final c = ClassRoom(
      id: id,
      title: t,
      totalMapel: totalMapel.clamp(1, 10),
      teacherName: biodata.name,
      teacherEmail: biodata.email,
      code: code,
      subjects: subjects,
      studentEmails: [],
      createdAt: DateTime.now(),
    );
    classes.insert(0, c);

    // Seed classwork (materials + one assignment + announcement)
    _seedClassContent(c);

    _notify('Kelas dibuat', 'Kode kelas: $code');
    await saveToStorage();
    notifyListeners();
    return c;
  }

  Future<bool> joinClass({required String code}) async {
    if (role != Role.siswa) throw Exception('Hanya siswa yang dapat bergabung kelas.');
    final c = findClassByCode(code);
    if (c == null) return false;
    final email = biodata.email.trim();
    if (!c.studentEmails.contains(email)) {
      c.studentEmails.add(email);
      _notify('Bergabung kelas', 'Kamu masuk ke "${c.title}"');
      await saveToStorage();
      notifyListeners();
    }
    return true;
  }

  Future<void> leaveClass(String classId) async {
    final c = findClassById(classId);
    if (c == null) return;
    final email = biodata.email.trim();
    c.studentEmails.remove(email);
    _notify('Keluar kelas', 'Kamu keluar dari "${c.title}"');
    await saveToStorage();
    notifyListeners();
  }

  Future<void> deleteClass(String classId) async {
    final c = findClassById(classId);
    if (c == null) return;
    if (role != Role.guru || c.teacherEmail != biodata.email.trim()) {
      throw Exception('Tidak punya akses menghapus kelas.');
    }
    classes.removeWhere((x) => x.id == classId);
    posts.removeWhere((p) => p.classId == classId);
    assignments.removeWhere((a) => a.classId == classId);
    submissions.removeWhere((s) => s.classId == classId);
    materials.removeWhere((m) => m.classId == classId);
    todayAttendanceCodeByClass.remove(classId);
    attendanceHistoryByClass.remove(classId);

    _notify('Kelas dihapus', c.title);
    await saveToStorage();
    notifyListeners();
  }

  // ===== Stream =====
  Future<void> addPost({required String classId, required String content, required bool isAnnouncement}) async {
    final t = content.trim();
    if (t.isEmpty) return;
    if (isAnnouncement && role != Role.guru) {
      throw Exception('Hanya guru dapat membuat pengumuman.');
    }
    posts.insert(
      0,
      ClassPost(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        classId: classId,
        authorEmail: biodata.email,
        authorName: biodata.name,
        content: t,
        isAnnouncement: isAnnouncement,
        createdAt: DateTime.now(),
      ),
    );
    _notify(isAnnouncement ? 'Pengumuman baru' : 'Postingan baru', t.length > 44 ? '${t.substring(0, 44)}…' : t);
    await saveToStorage();
    notifyListeners();
  }

  // ===== Classwork (Assignments) =====
  Future<void> createAssignment({
    required String classId,
    required String title,
    required String description,
    required DateTime dueAt,
    required int points,
  }) async {
    if (role != Role.guru) throw Exception('Hanya guru yang dapat membuat tugas.');
    final t = title.trim();
    if (t.isEmpty) throw Exception('Judul tugas wajib diisi.');
    assignments.insert(
      0,
      Assignment(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        classId: classId,
        title: t,
        description: description.trim(),
        dueAt: dueAt,
        points: points.clamp(1, 200),
      ),
    );
    _notify('Tugas dibuat', t);
    await saveToStorage();
    notifyListeners();
  }

  Future<void> submitAssignment({
    required String assignmentId,
    required String content,
  }) async {
    if (role != Role.siswa) throw Exception('Hanya siswa yang dapat mengumpulkan tugas.');
    final t = content.trim();
    if (t.isEmpty) throw Exception('Isi jawaban / link wajib diisi.');
    final a = assignments.firstWhere((x) => x.id == assignmentId);
    final existing = mySubmissionFor(assignmentId);
    if (existing != null) {
      existing.content = t;
      existing.grade = null;
      existing.feedback = null;
    } else {
      submissions.insert(
        0,
        Submission(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          assignmentId: assignmentId,
          classId: a.classId,
          studentEmail: biodata.email,
          studentName: biodata.name,
          content: t,
          submittedAt: DateTime.now(),
        ),
      );
    }
    _notify('Tugas dikumpulkan', a.title);
    await saveToStorage();
    notifyListeners();
  }

  Future<void> gradeSubmission({
    required String submissionId,
    required int grade,
    String? feedback,
  }) async {
    if (role != Role.guru) throw Exception('Hanya guru yang dapat memberi nilai.');
    final s = submissions.firstWhere((x) => x.id == submissionId);
    final a = assignments.firstWhere((x) => x.id == s.assignmentId);
    s.grade = grade.clamp(0, a.points);
    s.feedback = (feedback ?? '').trim().isEmpty ? null : feedback!.trim();
    _notify('Nilai diperbarui', '${s.studentName} • ${a.title}');
    await saveToStorage();
    notifyListeners();
  }

  // ===== Attendance =====
  String attendanceCodeFor(String classId) {
    return todayAttendanceCodeByClass[classId] ??= _randomCode();
  }

  List<String> attendanceHistoryFor(String classId) => attendanceHistoryByClass[classId] ?? const [];

  Future<void> regenerateAttendanceCode(String classId) async {
    if (role != Role.guru) throw Exception('Hanya guru dapat generate kode.');
    todayAttendanceCodeByClass[classId] = _randomCode();
    _notify('Kode absensi baru', todayAttendanceCodeByClass[classId]!);
    await saveToStorage();
    notifyListeners();
  }

  Future<bool> submitAttendance(String classId, String code) async {
    final expected = attendanceCodeFor(classId).toUpperCase();
    if (code.trim().toUpperCase() != expected) return false;
    final list = attendanceHistoryByClass[classId] ??= [];
    list.insert(0, '${DateTime.now().toIso8601String()} • ${biodata.name} (${biodata.email})');
    _notify('Absensi berhasil', 'Kamu tercatat hadir');
    await saveToStorage();
    notifyListeners();
    return true;
  }

  // ===== Quiz (per-class demo) =====
  void ensureQuizSeed(String classId) {
    quizActiveByClass.putIfAbsent(classId, () => false);
    quizQuestionByClass.putIfAbsent(classId, () => 'Apa hasil 2 + 3?');
    quizOptionsByClass.putIfAbsent(classId, () => ['4', '5', '6', '8']);
    quizCorrectIndexByClass.putIfAbsent(classId, () => 1);
    quizResultsByClass.putIfAbsent(classId, () => []);
  }

  Future<void> startQuiz(String classId, {String? question, List<String>? options, int? correctIndex}) async {
    if (role != Role.guru) throw Exception('Hanya guru dapat memulai quiz.');
    ensureQuizSeed(classId);
    if (question != null) quizQuestionByClass[classId] = question;
    if (options != null) quizOptionsByClass[classId] = options;
    if (correctIndex != null) quizCorrectIndexByClass[classId] = correctIndex;
    quizActiveByClass[classId] = true;
    _notify('Quiz dimulai', quizQuestionByClass[classId] ?? '');
    await saveToStorage();
    notifyListeners();
  }

  Future<void> endQuiz(String classId) async {
    ensureQuizSeed(classId);
    quizActiveByClass[classId] = false;
    _notify('Quiz selesai', '');
    await saveToStorage();
    notifyListeners();
  }

  Future<void> submitQuizAnswer(String classId, int answerIndex) async {
    ensureQuizSeed(classId);
    final correct = answerIndex == (quizCorrectIndexByClass[classId] ?? 0);
    final opts = quizOptionsByClass[classId] ?? const [];
    quizResultsByClass[classId]!.insert(0, {
      'name': biodata.name,
      'email': biodata.email,
      'answer': answerIndex >= 0 && answerIndex < opts.length ? opts[answerIndex] : '-',
      'correct': correct,
      'at': DateTime.now().toIso8601String(),
    });
    _notify('Jawaban quiz terkirim', correct ? 'Benar' : 'Salah');
    await saveToStorage();
    notifyListeners();
  }

  // ===== Profile =====
  Future<void> saveBiodata(Biodata b) async {
    biodata = b;
    await saveToStorage();
    notifyListeners();
  }

  // ===== Notes & Discussions (Material Detail) =====
  Future<void> saveNote(String materialId, String note) async {
    notesByMaterial[materialId] = note;
    await saveToStorage();
    notifyListeners();
  }

  Future<void> addDiscussion(String materialId, String message) async {
    final t = message.trim();
    if (t.isEmpty) return;
    final list = discussionsByMaterial[materialId] ??= [];
    list.insert(0, '${biodata.name}: $t');
    await saveToStorage();
    notifyListeners();
  }

  // ===== Helpers =====
  void _notify(String title, String body) {
    notifications.insert(
      0,
      NotificationItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        at: DateTime.now(),
      ),
    );
    if (notifications.length > 30) notifications.removeRange(30, notifications.length);
  }

  String _randomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  List<String> _pickSubjects(int n) {
    const pool = ['Matematika', 'Bahasa', 'IPA', 'IPS', 'Informatika', 'Agama', 'Seni', 'Olahraga', 'English', 'Umum'];
    final take = n.clamp(1, pool.length);
    return pool.take(take).toList();
  }

  void _seedDemo() {
    // Accounts
    accounts = [
      UserAccount(email: 'guru@edusmart.demo', name: 'Bu Sinta (Guru)', password: '123456', role: Role.guru),
      UserAccount(email: 'siswa@edusmart.demo', name: 'Rafolio (Siswa)', password: '123456', role: Role.siswa),
    ];

    // Default session (logged out)
    isLoggedIn = false;
    keepSignedIn = true;
    role = Role.siswa;
    accMode = AccessibilityMode.visual;
    themeVariant = ThemeVariant.modern;
    isDarkMode = false;
    tabIndex = 0;

    biodata = Biodata();

    notifications = [
      NotificationItem(id: 'n1', title: 'Tips', body: 'Gunakan tab Kelas untuk bergabung atau membuat kelas.', at: DateTime.now()),
    ];

    classes = [];
    posts = [];
    assignments = [];
    submissions = [];
    materials = [];

    // seed one example class for demo
    final demoClass = ClassRoom(
      id: 'c1',
      title: 'XI RPL • EduSmart Demo',
      totalMapel: 4,
      teacherName: 'Bu Sinta (Guru)',
      teacherEmail: 'guru@edusmart.demo',
      code: 'EDU123',
      subjects: _pickSubjects(4),
      studentEmails: ['siswa@edusmart.demo'],
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    );
    classes.add(demoClass);
    _seedClassContent(demoClass);

    // initial attendance and quiz seeds
    todayAttendanceCodeByClass[demoClass.id] = 'ABCD12';
    attendanceHistoryByClass[demoClass.id] = [
      '${DateTime.now().subtract(const Duration(days: 1)).toIso8601String()} • Rafolio (siswa@edusmart.demo)',
    ];
    ensureQuizSeed(demoClass.id);
  }

  void _seedClassContent(ClassRoom c) {
    // Banner-like stream welcome announcement
    posts.add(
      ClassPost(
        id: 'p_${c.id}',
        classId: c.id,
        authorEmail: c.teacherEmail,
        authorName: c.teacherName,
        content: 'Selamat datang di kelas "${c.title}". Silakan cek materi dan tugas pada tab Tugas.',
        isAnnouncement: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    );

    // Seed materials and one assignment
    final subs = c.subjects.isEmpty ? _pickSubjects(c.totalMapel) : c.subjects;
    for (int i = 0; i < subs.length; i++) {
      materials.add(
        MaterialItem(
          id: 'm_${c.id}_$i',
          classId: c.id,
          title: '${subs[i]} • Pengantar (Demo)',
          subject: subs[i],
          type: i % 3 == 0 ? 'PDF' : (i % 3 == 1 ? 'Slide' : 'Video'),
          progress: (i * 17) % 100,
        ),
      );
    }

    assignments.add(
      Assignment(
        id: 'a_${c.id}_1',
        classId: c.id,
        title: 'Tugas 1 • Ringkasan Materi',
        description: 'Tulis ringkasan 1 halaman tentang materi pengantar. (Demo)',
        dueAt: DateTime.now().add(const Duration(days: 5)),
        points: 100,
      ),
    );
  }
}
