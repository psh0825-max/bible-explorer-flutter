import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/bottom_nav.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final level = ref.watch(levelProvider);
    final readingProgress = ref.watch(readingProgressProvider);
    final announcements = ref.watch(announcementsProvider);
    final streak = ref.watch(streakProvider);

    final chaptersRead = readingProgress.length;
    final xp = level['xp'] as int;
    final lvl = level['level'] as int;
    final lvlTitle = level['title'] as String;
    final progress = level['progress'] as double;
    final nextXp = level['nextXp'] as int;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(announcementsProvider),
            color: AppTheme.primary,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '안녕하세요, ${session?.name ?? ''}님! 👋',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  if (session?.className != null)
                                    Text(
                                      session!.className!,
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                    ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.go('/student/profile'),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.purpleGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text('👤', style: TextStyle(fontSize: 22)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Level card
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          borderColor: AppTheme.primary.withOpacity(0.4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Lv.$lvl $lvlTitle',
                                        style: const TextStyle(
                                          color: AppTheme.gold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$xp XP',
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.gold.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: AppTheme.gold.withOpacity(0.3)),
                                    ),
                                    child: Text(
                                      '다음: $nextXp XP',
                                      style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: AppTheme.border,
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gold),
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Stats row
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                icon: '📖',
                                value: '$chaptersRead',
                                label: '읽은 장',
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: streak.when(
                                data: (s) => StatCard(
                                  icon: '🔥',
                                  value: '${s['current'] ?? 0}일',
                                  label: '연속 학습',
                                  color: const Color(0xFFEF4444),
                                ),
                                loading: () => const StatCard(
                                    icon: '🔥', value: '-', label: '연속 학습', color: Color(0xFFEF4444)),
                                error: (_, __) => const StatCard(
                                    icon: '🔥', value: '0일', label: '연속 학습', color: Color(0xFFEF4444)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Quick actions
                        const Text(
                          '빠른 탐험',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.9,
                          children: [
                            _QuickAction(icon: '📖', label: '성경 읽기', color: AppTheme.primary,
                                onTap: () => context.go('/student/bible')),
                            _QuickAction(icon: '🎯', label: '퀴즈', color: const Color(0xFF10B981),
                                onTap: () => context.go('/student/quiz')),
                            _QuickAction(icon: '💬', label: 'AI 채팅', color: AppTheme.accent,
                                onTap: () => context.go('/student/chat')),
                            _QuickAction(icon: '📝', label: '암송', color: const Color(0xFFF59E0B),
                                onTap: () => context.go('/student/memorize')),
                            _QuickAction(icon: '🏆', label: '리더보드', color: const Color(0xFF8B5CF6),
                                onTap: () => context.go('/student/leaderboard')),
                            _QuickAction(icon: '🃏', label: '카드', color: const Color(0xFFEC4899),
                                onTap: () => context.go('/student/cards')),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Announcements
                        const Text(
                          '공지사항',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        announcements.when(
                          data: (list) => list.isEmpty
                              ? const GlassCard(
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Text('공지사항이 없습니다',
                                          style: TextStyle(color: AppTheme.textMuted)),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: list.take(3).map((a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: GlassCard(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          const Text('📢', style: TextStyle(fontSize: 20)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              a.message,
                                              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )).toList(),
                                ),
                          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 0),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
