import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../widgets/glass_card.dart';

// Preset reading plans
const List<Map<String, dynamic>> kReadingPlans = [
  {
    'id': 'genesis',
    'name': '창세기 완독',
    'desc': '30일 동안 창세기를 읽습니다',
    'days': 30,
    'emoji': '🌱',
    'color': 0xFF059669,
    'books': ['1'],
  },
  {
    'id': 'nt_30',
    'name': '신약 핵심 30일',
    'desc': '30일 동안 신약 핵심 구절을 읽습니다',
    'days': 30,
    'emoji': '✝️',
    'color': 0xFF2563EB,
    'books': ['40', '41', '42', '43'],
  },
  {
    'id': 'psalms',
    'name': '시편 50일',
    'desc': '50일 동안 시편을 읽습니다',
    'days': 50,
    'emoji': '🎵',
    'color': 0xFF7C3AED,
    'books': ['19'],
  },
  {
    'id': 'proverbs',
    'name': '잠언 31일',
    'desc': '31일 동안 잠언을 하루 한 장씩 읽습니다',
    'days': 31,
    'emoji': '💡',
    'color': 0xFFF59E0B,
    'books': ['20'],
  },
  {
    'id': 'bible_1year',
    'name': '성경 1년 완독',
    'desc': '365일 동안 성경 전체를 완독합니다',
    'days': 365,
    'emoji': '📖',
    'color': 0xFFDC2626,
    'books': [],
  },
  {
    'id': 'gospels',
    'name': '4복음서 읽기',
    'desc': '40일 동안 4복음서를 읽습니다',
    'days': 40,
    'emoji': '🕊️',
    'color': 0xFF0891B2,
    'books': ['40', '41', '42', '43'],
  },
];

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('읽기 계획')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header
            GlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AppTheme.primary.withOpacity(0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('📅', style: TextStyle(fontSize: 32)),
                  SizedBox(height: 8),
                  Text(
                    '읽기 계획',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '원하는 읽기 계획을 선택하고 성경을 체계적으로 읽어보세요',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '추천 읽기 계획',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...kReadingPlans.map((plan) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PlanCard(plan: plan, onStart: () => _showPlanDetail(context, plan)),
            )),
          ],
        ),
      ),
    );
  }

  void _showPlanDetail(BuildContext context, Map<String, dynamic> plan) {
    final color = Color(plan['color'] as int);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(plan['emoji'], style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan['name'],
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      Text('${plan['days']}일 계획', style: TextStyle(color: color)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(plan['desc'], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                text: '성경 읽기 시작',
                onPressed: () {
                  Navigator.pop(ctx);
                  context.go('/student/bible');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Map<String, dynamic> plan;
  final VoidCallback onStart;

  const _PlanCard({required this.plan, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final color = Color(plan['color'] as int);
    return GestureDetector(
      onTap: onStart,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(plan['emoji'], style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan['name'],
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    plan['desc'],
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${plan['days']}일',
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textMuted, size: 14),
          ],
        ),
      ),
    );
  }
}
