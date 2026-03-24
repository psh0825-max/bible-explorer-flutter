import 'package:flutter/material.dart';
import '../services/local_storage.dart';

class StatsProvider with ChangeNotifier {
  int get points => LocalStorage.getPoints();
  int get readChapters => LocalStorage.getReadingProgress().length;
  int get streakDays => LocalStorage.getStreak()['current'] as int? ?? 0;
  int get quizCount => LocalStorage.getQuizResults().length;
  int get memorizationCount =>
      LocalStorage.getMemorization().where((m) => m['status'] == 'completed').length;
  List<String> get badges => LocalStorage.getEarnedBadgeTypes();

  void refresh() => notifyListeners();

  Future<void> markRead(String book, int chapter) async {
    await LocalStorage.markChapterRead(book, chapter);
    await LocalStorage.updateStreak();
    _checkBadges();
    notifyListeners();
  }

  Future<void> saveQuiz(Map<String, dynamic> result) async {
    await LocalStorage.saveQuizResult(result);
    _checkBadges();
    notifyListeners();
  }

  void _checkBadges() {
    final reading = LocalStorage.getReadingProgress().length;
    final streak = LocalStorage.getStreak()['current'] as int? ?? 0;
    final pts = LocalStorage.getPoints();
    final quizzes = LocalStorage.getQuizResults();
    final memos = LocalStorage.getMemorization().where((m) => m['status'] == 'completed').length;

    if (reading >= 1) LocalStorage.earnBadge('first_read');
    if (reading >= 10) LocalStorage.earnBadge('read_10');
    if (reading >= 50) LocalStorage.earnBadge('read_50');
    if (reading >= 100) LocalStorage.earnBadge('read_100');
    if (streak >= 3) LocalStorage.earnBadge('streak_3');
    if (streak >= 7) LocalStorage.earnBadge('streak_7');
    if (streak >= 30) LocalStorage.earnBadge('streak_30');
    if (quizzes.isNotEmpty) LocalStorage.earnBadge('first_quiz');
    if (quizzes.any((q) => q['score'] == q['total'])) LocalStorage.earnBadge('quiz_perfect');
    if (memos >= 1) LocalStorage.earnBadge('first_memo');
    if (memos >= 10) LocalStorage.earnBadge('memo_10');
    if (pts >= 100) LocalStorage.earnBadge('points_100');
    if (pts >= 500) LocalStorage.earnBadge('points_500');
  }
}
