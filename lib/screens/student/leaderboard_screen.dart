import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/bottom_nav.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final leaderboard = ref.watch(leaderboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('리더보드'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(leaderboardProvider),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: leaderboard.when(
          data: (entries) {
            if (entries.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🏆', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 16),
                    Text('리더보드 데이터가 없습니다', style: TextStyle(color: AppTheme.textSecondary)),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length + 1,
              itemBuilder: (ctx, i) {
                if (i == 0) {
                  // Top 3 podium
                  if (entries.length >= 3) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _Podium(entries: entries),
                    );
                  }
                  return const SizedBox.shrink();
                }
                final entry = entries[i - 1];
                final isMe = entry.userId == session?.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isMe ? AppTheme.gold.withOpacity(0.5) : AppTheme.border,
                        width: isMe ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            _rankEmoji(entry.rank),
                            style: const TextStyle(fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _levelColor(entry.level).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              'Lv',
                              style: TextStyle(
                                color: _levelColor(entry.level),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    entry.name,
                                    style: TextStyle(
                                      color: isMe ? AppTheme.gold : AppTheme.textPrimary,
                                      fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.gold.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('나', style: TextStyle(color: AppTheme.gold, fontSize: 10)),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                'Lv.${entry.level} ${getLevelTitle(entry.level)}',
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${entry.totalPoints}',
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const Text('XP', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
          error: (_, __) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('연결 오류', style: TextStyle(color: AppTheme.textMuted)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => ref.invalidate(leaderboardProvider),
                  child: const Text('다시 시도'),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 3),
    );
  }

  String _rankEmoji(int rank) {
    switch (rank) {
      case 1: return '🥇';
      case 2: return '🥈';
      case 3: return '🥉';
      default: return '$rank';
    }
  }

  Color _levelColor(int level) {
    for (final t in kLevelTitles) {
      if (level >= (t['min'] as int) && level <= (t['max'] as int)) {
        return Color(t['color'] as int);
      }
    }
    return AppTheme.gold;
  }
}

class _Podium extends StatelessWidget {
  final List entries;
  const _Podium({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 2nd place
        _PodiumItem(entry: entries[1], height: 80, rank: 2),
        const SizedBox(width: 12),
        // 1st place
        _PodiumItem(entry: entries[0], height: 100, rank: 1),
        const SizedBox(width: 12),
        // 3rd place
        _PodiumItem(entry: entries[2], height: 60, rank: 3),
      ],
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final dynamic entry;
  final double height;
  final int rank;
  const _PodiumItem({required this.entry, required this.height, required this.rank});

  @override
  Widget build(BuildContext context) {
    const rankEmojis = {1: '🥇', 2: '🥈', 3: '🥉'};
    final colors = {
      1: AppTheme.gold,
      2: const Color(0xFFC0C0C0),
      3: const Color(0xFFCD7F32),
    };
    final color = colors[rank]!;

    return Expanded(
      child: Column(
        children: [
          Text(rankEmojis[rank]!, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 4),
          Text(
            entry.name,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text('${entry.totalPoints} XP', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          const SizedBox(height: 8),
          Container(
            height: height,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border.all(color: color.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
