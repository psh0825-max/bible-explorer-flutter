import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../core/constants.dart';

class StorageService {
  static const _sessionKey = 'session';
  static const _readingProgressKey = 'reading_progress';
  static const _pointsKey = 'points';
  static const _streakKey = 'streak';
  static const _badgesKey = 'badges';
  static const _quizResultsKey = 'quiz_results';
  static const _memoProgressKey = 'memo_progress';
  static const _friendshipKey = 'friendship';
  static const _collectedCardsKey = 'collected_cards';

  // Session
  static Future<void> saveSession(UserSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  static Future<UserSession?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_sessionKey);
    if (str == null) return null;
    try {
      return UserSession.fromJson(jsonDecode(str) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // Reading Progress
  static Future<Set<String>> getReadingProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_readingProgressKey) ?? [];
    return list.toSet();
  }

  static Future<void> markChapterRead(String bookNum, int chapter) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$bookNum-$chapter';
    final list = prefs.getStringList(_readingProgressKey) ?? [];
    if (!list.contains(key)) {
      list.add(key);
      await prefs.setStringList(_readingProgressKey, list);
    }
  }

  static Future<bool> isChapterRead(String bookNum, int chapter) async {
    final progress = await getReadingProgress();
    return progress.contains('$bookNum-$chapter');
  }

  static Future<void> setReadingProgress(List<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readingProgressKey, keys);
  }

  // Points / XP
  static Future<int> getPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  static Future<void> addPoints(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_pointsKey) ?? 0;
    await prefs.setInt(_pointsKey, current + amount);
  }

  static Future<void> setPoints(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pointsKey, amount);
  }

  // Streak
  static Future<Map<String, dynamic>> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_streakKey);
    if (str == null) {
      return {'current': 0, 'longest': 0, 'lastDate': ''};
    }
    return Map<String, dynamic>.from(jsonDecode(str) as Map);
  }

  static Future<void> updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final streak = await getStreak();
    final lastDate = streak['lastDate'] as String? ?? '';

    if (lastDate == todayStr) return;

    int current = streak['current'] as int? ?? 0;
    int longest = streak['longest'] as int? ?? 0;

    if (lastDate.isNotEmpty) {
      final last = DateTime.tryParse(lastDate);
      if (last != null) {
        final diff = today.difference(last).inDays;
        if (diff == 1) {
          current += 1;
        } else if (diff > 1) {
          current = 1;
        }
      }
    } else {
      current = 1;
    }

    if (current > longest) longest = current;

    await prefs.setString(
        _streakKey,
        jsonEncode({
          'current': current,
          'longest': longest,
          'lastDate': todayStr,
        }));
  }

  // Badges
  static Future<List<String>> getBadges() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_badgesKey) ?? [];
  }

  static Future<bool> earnBadge(String badgeId) async {
    final prefs = await SharedPreferences.getInstance();
    final badges = prefs.getStringList(_badgesKey) ?? [];
    if (badges.contains(badgeId)) return false;
    badges.add(badgeId);
    await prefs.setStringList(_badgesKey, badges);
    return true;
  }

  static Future<void> setBadges(List<String> badges) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_badgesKey, badges);
  }

  // Quiz Results
  static Future<List<Map<String, dynamic>>> getQuizResults() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_quizResultsKey);
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> saveQuizResult(
      String quizId, int score, int total) async {
    final prefs = await SharedPreferences.getInstance();
    final results = await getQuizResults();
    results.add({
      'quizId': quizId,
      'score': score,
      'total': total,
      'completedAt': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_quizResultsKey, jsonEncode(results));
  }

  // Memorization Progress
  static Future<Map<String, String>> getMemoProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_memoProgressKey);
    if (str == null) return {};
    return Map<String, String>.from(jsonDecode(str) as Map);
  }

  static Future<void> saveMemoProgress(
      String verseRef, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final progress = await getMemoProgress();
    progress[verseRef] = status;
    await prefs.setString(_memoProgressKey, jsonEncode(progress));
  }

  // Friendship (AI chat intimacy)
  static Future<Map<String, dynamic>> getFriendship() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_friendshipKey);
    if (str == null) return {'intimacy': 0, 'chatCount': 0};
    return Map<String, dynamic>.from(jsonDecode(str) as Map);
  }

  static Future<void> addFriendshipPoints(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final f = await getFriendship();
    final current = f['intimacy'] as int? ?? 0;
    final chatCount = (f['chatCount'] as int? ?? 0) + 1;
    final newIntimacy = (current + amount).clamp(0, 100);
    await prefs.setString(
        _friendshipKey,
        jsonEncode({'intimacy': newIntimacy, 'chatCount': chatCount}));
  }

  // Collected Cards
  static Future<List<String>> getCollectedCards() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_collectedCardsKey) ?? [];
  }

  static Future<void> collectCard(String cardId) async {
    final prefs = await SharedPreferences.getInstance();
    final cards = prefs.getStringList(_collectedCardsKey) ?? [];
    if (!cards.contains(cardId)) {
      cards.add(cardId);
      await prefs.setStringList(_collectedCardsKey, cards);
    }
  }

  // Check and award badges based on progress
  static Future<List<String>> checkAndAwardBadges({
    required int chaptersRead,
    required int quizzesTaken,
    required int memorizedVerses,
    required int points,
    required int streak,
  }) async {
    final awarded = <String>[];

    Future<void> check(String id, bool condition) async {
      if (condition) {
        final earned = await earnBadge(id);
        if (earned) awarded.add(id);
      }
    }

    await check('first_read', chaptersRead >= 1);
    await check('read_10', chaptersRead >= 10);
    await check('read_50', chaptersRead >= 50);
    await check('read_100', chaptersRead >= 100);
    await check('first_quiz', quizzesTaken >= 1);
    await check('first_memo', memorizedVerses >= 1);
    await check('memo_10', memorizedVerses >= 10);
    await check('streak_7', streak >= 7);
    await check('streak_30', streak >= 30);
    await check('points_100', points >= 100);
    await check('points_500', points >= 500);
    await check('points_1000', points >= 1000);

    return awarded;
  }
}
