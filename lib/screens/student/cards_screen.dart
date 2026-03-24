import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/student_provider.dart';

const List<Map<String, dynamic>> kBibleCards = [
  {'id': 'adam', 'name': '아담', 'desc': '인류의 첫 번째 사람', 'emoji': '🌱', 'rarity': 'common', 'points': 5},
  {'id': 'noah', 'name': '노아', 'desc': '방주를 만든 의로운 사람', 'emoji': '🚢', 'rarity': 'rare', 'points': 15},
  {'id': 'abraham', 'name': '아브라함', 'desc': '믿음의 조상', 'emoji': '⭐', 'rarity': 'epic', 'points': 25},
  {'id': 'moses', 'name': '모세', 'desc': '이스라엘을 이집트에서 인도한 지도자', 'emoji': '🔥', 'rarity': 'legendary', 'points': 50},
  {'id': 'david', 'name': '다윗', 'desc': '이스라엘의 위대한 왕', 'emoji': '👑', 'rarity': 'epic', 'points': 30},
  {'id': 'solomon', 'name': '솔로몬', 'desc': '지혜로운 왕', 'emoji': '💎', 'rarity': 'epic', 'points': 30},
  {'id': 'elijah', 'name': '엘리야', 'desc': '불마차를 타고 승천한 선지자', 'emoji': '⚡', 'rarity': 'rare', 'points': 20},
  {'id': 'daniel', 'name': '다니엘', 'desc': '사자 굴에서 살아남은 선지자', 'emoji': '🦁', 'rarity': 'rare', 'points': 20},
  {'id': 'mary', 'name': '마리아', 'desc': '예수님의 어머니', 'emoji': '🌸', 'rarity': 'legendary', 'points': 50},
  {'id': 'peter', 'name': '베드로', 'desc': '예수님의 수제자', 'emoji': '🐟', 'rarity': 'epic', 'points': 25},
  {'id': 'paul', 'name': '바울', 'desc': '이방인의 사도', 'emoji': '✉️', 'rarity': 'legendary', 'points': 50},
  {'id': 'john', 'name': '요한', 'desc': '사랑받는 제자', 'emoji': '📖', 'rarity': 'epic', 'points': 25},
  {'id': 'ruth', 'name': '룻', 'desc': '충성스러운 며느리', 'emoji': '🌾', 'rarity': 'rare', 'points': 15},
  {'id': 'esther', 'name': '에스더', 'desc': '유대 민족을 구한 왕비', 'emoji': '👸', 'rarity': 'epic', 'points': 30},
  {'id': 'joseph', 'name': '요셉', 'desc': '꿈을 해석한 지혜로운 사람', 'emoji': '🎨', 'rarity': 'rare', 'points': 20},
  {'id': 'joshua', 'name': '여호수아', 'desc': '가나안 땅을 정복한 지도자', 'emoji': '⚔️', 'rarity': 'rare', 'points': 15},
  {'id': 'samson', 'name': '삼손', 'desc': '힘이 센 사사', 'emoji': '💪', 'rarity': 'common', 'points': 10},
  {'id': 'jonah', 'name': '요나', 'desc': '물고기 뱃속에서 살아남은 선지자', 'emoji': '🐋', 'rarity': 'common', 'points': 10},
];

const _rarityColors = {
  'common': Color(0xFF6B7280),
  'rare': Color(0xFF3B82F6),
  'epic': Color(0xFF8B5CF6),
  'legendary': Color(0xFFF59E0B),
};

const _rarityNames = {
  'common': '일반',
  'rare': '희귀',
  'epic': '에픽',
  'legendary': '전설',
};

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collected = ref.watch(collectedCardsProvider);
    final collectedCount = collected.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('성경 인물 카드'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$collectedCount/${kBibleCards.length}',
                style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: collectedCount / kBibleCards.length,
                      backgroundColor: AppTheme.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gold),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '수집 완료: $collectedCount / ${kBibleCards.length}',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: kBibleCards.length,
                itemBuilder: (ctx, i) {
                  final card = kBibleCards[i];
                  final isCollected = collected.contains(card['id']);
                  final color = _rarityColors[card['rarity']]!;
                  return _CardWidget(card: card, isCollected: isCollected, color: color, ref: ref);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final Map<String, dynamic> card;
  final bool isCollected;
  final Color color;
  final WidgetRef ref;

  const _CardWidget({
    required this.card,
    required this.isCollected,
    required this.color,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isCollected ? null : () async {
        await ref.read(collectedCardsProvider.notifier).collect(card['id'], card['points'] as int);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🎉 ${card['name']} 카드 수집! +${card['points']} XP'),
              backgroundColor: color,
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCollected
                ? [color.withOpacity(0.2), color.withOpacity(0.05)]
                : [AppTheme.bgCard, AppTheme.bgCard2],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCollected ? color.withOpacity(0.6) : AppTheme.border,
            width: isCollected ? 1.5 : 1,
          ),
          boxShadow: isCollected ? [
            BoxShadow(color: color.withOpacity(0.2), blurRadius: 8, spreadRadius: 1),
          ] : null,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    card['emoji'],
                    style: TextStyle(
                      fontSize: 40,
                      color: isCollected ? null : AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    card['name'],
                    style: TextStyle(
                      color: isCollected ? AppTheme.textPrimary : AppTheme.textMuted,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card['desc'],
                    style: TextStyle(
                      color: isCollected ? AppTheme.textSecondary : AppTheme.textMuted,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      _rarityNames[card['rarity']]!,
                      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            if (!isCollected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.lock_outline, color: Colors.white54, size: 32),
                  ),
                ),
              ),
            if (isCollected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
