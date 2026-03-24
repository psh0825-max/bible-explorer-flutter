import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/bottom_nav.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final level = ref.watch(levelProvider);
    final readingProgress = ref.watch(readingProgressProvider);
    final badges = ref.watch(badgesProvider);
    final streak = ref.watch(streakProvider);
    final memo = ref.watch(memoProvider);
    final collected = ref.watch(collectedCardsProvider);

    final xp = level['xp'] as int;
    final lvl = level['level'] as int;
    final lvlTitle = level['title'] as String;
    final progress = level['progress'] as double;
    final nextXp = level['nextXp'] as int;

    return Scaffold(
      appBar: AppBar(
        title: const Text('프로필'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.bgCard,
                  title: const Text('로그아웃', style: TextStyle(color: AppTheme.textPrimary)),
                  content: const Text('정말 로그아웃 하시겠어요?', style: TextStyle(color: AppTheme.textSecondary)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('취소', style: TextStyle(color: AppTheme.textMuted)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('로그아웃', style: TextStyle(color: AppTheme.error)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/');
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile header
            GlassCard(
              padding: const EdgeInsets.all(24),
              borderColor: AppTheme.primary.withOpacity(0.4),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppTheme.purpleGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(child: Text('👤', style: TextStyle(fontSize: 40))),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    session?.name ?? '',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (session?.className != null) ...[
                    const SizedBox(height: 4),
                    Text(session!.className!, style: const TextStyle(color: AppTheme.textMuted)),
                  ],
                  const SizedBox(height: 16),
                  // Level
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
                    ),
                    child: Text(
                      'Lv.$lvl $lvlTitle',
                      style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                    ),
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
                  const SizedBox(height: 6),
                  Text(
                    '$xp / $nextXp XP',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Stats grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatTile(icon: '📖', label: '읽은 장', value: '${readingProgress.length}', color: AppTheme.primary),
                badges.when(
                  data: (b) => _StatTile(icon: '🏅', label: '뱃지', value: '${b.length}', color: AppTheme.gold),
                  loading: () => const _StatTile(icon: '🏅', label: '뱃지', value: '-', color: AppTheme.gold),
                  error: (_, __) => const _StatTile(icon: '🏅', label: '뱃지', value: '0', color: AppTheme.gold),
                ),
                streak.when(
                  data: (s) => _StatTile(icon: '🔥', label: '연속 학습', value: '${s['current'] ?? 0}일', color: const Color(0xFFEF4444)),
                  loading: () => const _StatTile(icon: '🔥', label: '연속 학습', value: '-', color: Color(0xFFEF4444)),
                  error: (_, __) => const _StatTile(icon: '🔥', label: '연속 학습', value: '0일', color: Color(0xFFEF4444)),
                ),
                _StatTile(icon: '📝', label: '암송 구절', value: '${memo.values.where((s) => s == "completed").length}', color: const Color(0xFFF59E0B)),
                _StatTile(icon: '🃏', label: '수집 카드', value: '${collected.length}', color: const Color(0xFFEC4899)),
                _StatTile(icon: '⭐', label: '총 XP', value: '$xp', color: AppTheme.success),
              ],
            ),
            const SizedBox(height: 16),
            // Quick links
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  _ProfileLink(icon: Icons.military_tech_outlined, label: '뱃지 컬렉션', onTap: () => context.go('/student/badges')),
                  const Divider(color: AppTheme.border, height: 1),
                  _ProfileLink(icon: Icons.style_outlined, label: '카드 컬렉션', onTap: () => context.go('/student/cards')),
                  const Divider(color: AppTheme.border, height: 1),
                  _ProfileLink(icon: Icons.map_outlined, label: '읽기 계획', onTap: () => context.go('/student/plans')),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 4),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _StatTile({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileLink({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textSecondary),
      title: Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
      onTap: onTap,
    );
  }
}
