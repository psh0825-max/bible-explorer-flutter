import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/student_provider.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges = ref.watch(badgesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('뱃지 컬렉션')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: badges.when(
          data: (earned) {
            final earnedCount = earned.length;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Progress summary
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.cardGradient,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.gold.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text('🏅', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text(
                        '$earnedCount / ${kBadges.length}',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('획득한 뱃지', style: TextStyle(color: AppTheme.textMuted)),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: kBadges.isEmpty ? 0 : earnedCount / kBadges.length,
                          backgroundColor: AppTheme.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gold),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '획득한 뱃지',
                  style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: kBadges.map((badge) {
                    final isEarned = earned.contains(badge['id']);
                    return _BadgeItem(badge: badge, isEarned: isEarned);
                  }).toList(),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
          error: (_, __) => const Center(child: Text('뱃지를 불러올 수 없습니다', style: TextStyle(color: AppTheme.textMuted))),
        ),
      ),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool isEarned;

  const _BadgeItem({required this.badge, required this.isEarned});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: isEarned
            ? LinearGradient(
                colors: [AppTheme.gold.withOpacity(0.2), AppTheme.gold.withOpacity(0.05)],
              )
            : AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEarned ? AppTheme.gold.withOpacity(0.5) : AppTheme.border,
        ),
        boxShadow: isEarned
            ? [BoxShadow(color: AppTheme.gold.withOpacity(0.15), blurRadius: 8)]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Text(
                badge['icon'],
                style: TextStyle(
                  fontSize: 34,
                  color: isEarned ? null : AppTheme.textMuted,
                ),
              ),
              if (!isEarned)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline, color: Colors.white38, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            badge['name'],
            style: TextStyle(
              color: isEarned ? AppTheme.textPrimary : AppTheme.textMuted,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            badge['desc'],
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
