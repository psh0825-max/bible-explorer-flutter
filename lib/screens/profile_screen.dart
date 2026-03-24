import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../services/local_storage.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _allBadges = [
    {'type': 'first_read', 'name': '첫 발걸음', 'desc': '첫 번째 성경 장을 읽었습니다', 'icon': '📖'},
    {'type': 'read_10', 'name': '탐험가', 'desc': '10장을 읽었습니다', 'icon': '🗺️'},
    {'type': 'read_50', 'name': '모험가', 'desc': '50장을 읽었습니다', 'icon': '⛰️'},
    {'type': 'read_100', 'name': '정복자', 'desc': '100장을 읽었습니다', 'icon': '🏔️'},
    {'type': 'streak_3', 'name': '꾸준한 탐험가', 'desc': '3일 연속 읽기', 'icon': '🔥'},
    {'type': 'streak_7', 'name': '주간 챔피언', 'desc': '7일 연속 읽기', 'icon': '⭐'},
    {'type': 'streak_30', 'name': '전설의 탐험가', 'desc': '30일 연속 읽기', 'icon': '👑'},
    {'type': 'first_quiz', 'name': '퀴즈 도전자', 'desc': '첫 퀴즈를 풀었습니다', 'icon': '📝'},
    {'type': 'quiz_perfect', 'name': '완벽한 답', 'desc': '퀴즈 만점 달성', 'icon': '💯'},
    {'type': 'first_memo', 'name': '암송 시작', 'desc': '첫 구절을 암송했습니다', 'icon': '🗣️'},
    {'type': 'memo_10', 'name': '말씀 보관함', 'desc': '10구절 암송 완료', 'icon': '💎'},
    {'type': 'points_100', 'name': '100점 돌파', 'desc': '100 포인트 달성', 'icon': '🎯'},
    {'type': 'points_500', 'name': '500점 돌파', 'desc': '500 포인트 달성', 'icon': '🏆'},
    {'type': 'ai_chat', 'name': '질문하는 탐험가', 'desc': 'AI에게 첫 질문', 'icon': '💬'},
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final stats = context.watch<StatsProvider>();
    final earnedTypes = LocalStorage.getEarnedBadgeTypes();

    return Scaffold(
      appBar: AppBar(title: const Text('프로필', style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF8B5CF6)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(child: Text('🧑‍🚀', style: TextStyle(fontSize: 36))),
                  ),
                  const SizedBox(height: 12),
                  Text(auth.userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ProfileStat('포인트', '${stats.points}'),
                      _ProfileStat('읽기', '${stats.readChapters}장'),
                      _ProfileStat('연속', '${stats.streakDays}일'),
                      _ProfileStat('퀴즈', '${stats.quizCount}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Badges
            const Text('🏅 뱃지', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
              children: _allBadges.map((badge) {
                final earned = earnedTypes.contains(badge['type']);
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: earned ? AppColors.card : AppColors.card.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(14),
                    border: earned ? Border.all(color: AppColors.gold.withValues(alpha: 0.4)) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        badge['icon']!,
                        style: TextStyle(fontSize: 28, color: earned ? null : Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        badge['name']!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: earned ? AppColors.textPrimary : AppColors.textTertiary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        badge['desc']!,
                        style: TextStyle(fontSize: 9, color: earned ? AppColors.textSecondary : AppColors.textTertiary),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileStat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
      ],
    );
  }
}
