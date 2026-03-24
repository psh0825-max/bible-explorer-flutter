import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../core/constants.dart';
import 'auth_provider.dart';

// API Service provider
final apiServiceProvider = Provider<ApiService>((ref) {
  final session = ref.watch(authProvider).session;
  return ApiService(userId: session?.id, userRole: session?.role);
});

// Points
final pointsProvider = FutureProvider.autoDispose<int>((ref) async {
  return StorageService.getPoints();
});

final pointsNotifierProvider = NotifierProvider<PointsNotifier, int>(PointsNotifier.new);

class PointsNotifier extends Notifier<int> {
  @override
  int build() {
    _load();
    return 0;
  }

  Future<void> _load() async {
    state = await StorageService.getPoints();
  }

  Future<void> add(int amount, {String reason = ''}) async {
    await StorageService.addPoints(amount);
    state = await StorageService.getPoints();

    // Sync to server
    try {
      final api = ref.read(apiServiceProvider);
      await api.addPoints(amount, reason);
    } catch (_) {}
  }

  Future<void> refresh() => _load();
}

// Reading Progress
final readingProgressProvider =
    NotifierProvider<ReadingProgressNotifier, Set<String>>(
        ReadingProgressNotifier.new);

class ReadingProgressNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    _load();
    return {};
  }

  Future<void> _load() async {
    state = await StorageService.getReadingProgress();
  }

  bool isRead(String bookNum, int chapter) =>
      state.contains('$bookNum-$chapter');

  int countRead() => state.length;

  Future<void> markRead(String bookNum, int chapter) async {
    final key = '$bookNum-$chapter';
    if (state.contains(key)) return;

    await StorageService.markChapterRead(bookNum, chapter);
    state = {...state, key};

    // Award points
    await ref.read(pointsNotifierProvider.notifier).add(10,
        reason: '챕터 읽기: $bookNum-$chapter');

    // Update streak
    await StorageService.updateStreak();

    // Sync to server
    try {
      final api = ref.read(apiServiceProvider);
      await api.markChapterRead(bookNum, chapter);
    } catch (_) {}

    // Check badges
    await _checkBadges();
  }

  Future<void> _checkBadges() async {
    final count = state.length;
    final points = await StorageService.getPoints();
    final streak = await StorageService.getStreak();
    final memoProgress = await StorageService.getMemoProgress();
    final quizResults = await StorageService.getQuizResults();

    await StorageService.checkAndAwardBadges(
      chaptersRead: count,
      quizzesTaken: quizResults.length,
      memorizedVerses:
          memoProgress.values.where((s) => s == 'completed').length,
      points: points,
      streak: streak['current'] as int? ?? 0,
    );
  }
}

// Streak
final streakProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return StorageService.getStreak();
});

// Badges
final badgesProvider = FutureProvider.autoDispose<List<String>>((ref) {
  return StorageService.getBadges();
});

// Assignments
final assignmentsProvider =
    FutureProvider.autoDispose<List<Assignment>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getAssignments();
  } catch (_) {
    return [];
  }
});

// Announcements
final announcementsProvider =
    FutureProvider.autoDispose<List<Announcement>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getAnnouncements();
  } catch (_) {
    return [];
  }
});

// Quizzes
final quizzesProvider = FutureProvider.autoDispose<List<Quiz>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getQuizzes();
  } catch (_) {
    return [];
  }
});

// Leaderboard
final leaderboardProvider =
    FutureProvider.autoDispose<List<LeaderboardEntry>>((ref) async {
  final session = ref.watch(authProvider).session;
  final classCode = session?.classCode;
  if (classCode == null) return [];
  final api = ref.watch(apiServiceProvider);
  try {
    return await api.getLeaderboard(classCode);
  } catch (_) {
    return [];
  }
});

// Level info
final levelProvider = Provider<Map<String, dynamic>>((ref) {
  final points = ref.watch(pointsNotifierProvider);
  final level = getLevelFromXp(points);
  final title = getLevelTitle(level);
  final nextXp = getXpForNextLevel(points);
  return {
    'level': level,
    'title': title,
    'xp': points,
    'nextXp': nextXp,
    'progress': nextXp > 0 ? (points / nextXp).clamp(0.0, 1.0) : 1.0,
  };
});

// Friendship
final friendshipProvider =
    NotifierProvider<FriendshipNotifier, Map<String, dynamic>>(
        FriendshipNotifier.new);

class FriendshipNotifier extends Notifier<Map<String, dynamic>> {
  @override
  Map<String, dynamic> build() {
    _load();
    return {'intimacy': 0, 'chatCount': 0};
  }

  Future<void> _load() async {
    state = await StorageService.getFriendship();
  }

  Future<void> addPoints(int amount) async {
    await StorageService.addFriendshipPoints(amount);
    state = await StorageService.getFriendship();
  }

  String getFriendshipLabel() {
    final intimacy = state['intimacy'] as int? ?? 0;
    if (intimacy < 20) return '첫만남';
    if (intimacy < 50) return '친구';
    if (intimacy < 80) return '친한친구';
    return '절친';
  }
}

// Memorization
final memoProvider =
    NotifierProvider<MemoNotifier, Map<String, String>>(MemoNotifier.new);

class MemoNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    _load();
    return {};
  }

  Future<void> _load() async {
    state = await StorageService.getMemoProgress();
  }

  Future<void> save(String verseRef, String status) async {
    await StorageService.saveMemoProgress(verseRef, status);
    state = await StorageService.getMemoProgress();

    if (status == 'completed') {
      await ref.read(pointsNotifierProvider.notifier).add(20,
          reason: '암송 완료: $verseRef');

      try {
        final api = ref.read(apiServiceProvider);
        await api.saveMemorization(verseRef, status);
      } catch (_) {}

      // Check badges
      final count = state.values.where((s) => s == 'completed').length;
      await StorageService.earnBadge('first_memo');
      if (count >= 10) await StorageService.earnBadge('memo_10');
    }
  }

  int get completedCount =>
      state.values.where((s) => s == 'completed').length;

  int get learningCount =>
      state.values.where((s) => s == 'learning').length;
}

// Collected cards
final collectedCardsProvider =
    NotifierProvider<CollectedCardsNotifier, List<String>>(
        CollectedCardsNotifier.new);

class CollectedCardsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    state = await StorageService.getCollectedCards();
  }

  bool isCollected(String cardId) => state.contains(cardId);

  Future<void> collect(String cardId, int points) async {
    if (isCollected(cardId)) return;
    await StorageService.collectCard(cardId);
    state = [...state, cardId];
    await ref.read(pointsNotifierProvider.notifier).add(points,
        reason: '카드 수집: $cardId');
  }
}
