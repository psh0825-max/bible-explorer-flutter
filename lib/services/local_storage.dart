import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) throw Exception('LocalStorage not initialized');
    return _prefs!;
  }

  // Session
  static Map<String, dynamic>? getSession() {
    final raw = prefs.getString('session');
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  static Future<void> setSession(Map<String, dynamic> session) async {
    await prefs.setString('session', jsonEncode(session));
  }

  static Future<void> clearSession() async {
    await prefs.remove('session');
  }

  // Reading Progress
  static List<Map<String, dynamic>> getReadingProgress() {
    final raw = prefs.getString('reading');
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> markChapterRead(String book, int chapter) async {
    final progress = getReadingProgress();
    final exists = progress.any((r) => r['book'] == book && r['chapter'] == chapter);
    if (!exists) {
      progress.add({
        'book': book,
        'chapter': chapter,
        'completedAt': DateTime.now().toIso8601String(),
      });
      await prefs.setString('reading', jsonEncode(progress));
      await addPoints(10, '$book권 $chapter장 읽기 완료');
    }
  }

  static bool isChapterRead(String book, int chapter) {
    return getReadingProgress().any((r) => r['book'] == book && r['chapter'] == chapter);
  }

  // Points
  static int getPoints() {
    final records = getPointRecords();
    return records.fold<int>(0, (sum, r) => sum + (r['amount'] as int));
  }

  static List<Map<String, dynamic>> getPointRecords() {
    final raw = prefs.getString('points');
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> addPoints(int amount, String reason) async {
    final records = getPointRecords();
    records.add({
      'amount': amount,
      'reason': reason,
      'date': DateTime.now().toIso8601String(),
    });
    await prefs.setString('points', jsonEncode(records));
  }

  // Streak
  static Map<String, dynamic> getStreak() {
    final raw = prefs.getString('streak');
    if (raw == null) return {'current': 0, 'lastDate': null};
    return Map<String, dynamic>.from(jsonDecode(raw));
  }

  static Future<void> updateStreak() async {
    final streak = getStreak();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (streak['lastDate'] == today) return;

    final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
    if (streak['lastDate'] == yesterday) {
      streak['current'] = (streak['current'] as int) + 1;
    } else {
      streak['current'] = 1;
    }
    streak['lastDate'] = today;
    await prefs.setString('streak', jsonEncode(streak));
  }

  // Quiz Results
  static List<Map<String, dynamic>> getQuizResults() {
    final raw = prefs.getString('quizResults');
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> saveQuizResult(Map<String, dynamic> result) async {
    final results = getQuizResults();
    results.add(result);
    await prefs.setString('quizResults', jsonEncode(results));
    await addPoints((result['score'] as int) * 5, '퀴즈 완료: ${result['title']}');
  }

  // Memorization
  static List<Map<String, dynamic>> getMemorization() {
    final raw = prefs.getString('memorization');
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> saveMemorization(String verseRef, String verseText, String status) async {
    final memos = getMemorization();
    final idx = memos.indexWhere((m) => m['verseRef'] == verseRef);
    if (idx >= 0) {
      memos[idx]['status'] = status;
      if (status == 'completed') memos[idx]['completedAt'] = DateTime.now().toIso8601String();
    } else {
      memos.add({
        'verseRef': verseRef,
        'verseText': verseText,
        'status': status,
      });
    }
    await prefs.setString('memorization', jsonEncode(memos));
  }

  // Badges
  static List<String> getEarnedBadgeTypes() {
    return prefs.getStringList('badges') ?? [];
  }

  static Future<void> earnBadge(String type) async {
    final badges = getEarnedBadgeTypes();
    if (!badges.contains(type)) {
      badges.add(type);
      await prefs.setStringList('badges', badges);
      await addPoints(25, '배지 획득');
    }
  }
}
