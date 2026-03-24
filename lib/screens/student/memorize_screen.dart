import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';

// Key Bible verses for memorization
const List<Map<String, String>> kMemorizationVerses = [
  {'ref': '요 3:16', 'text': '하나님이 세상을 이처럼 사랑하사 독생자를 주셨으니 이는 그를 믿는 자마다 멸망하지 않고 영생을 얻게 하려 하심이라'},
  {'ref': '시 23:1', 'text': '여호와는 나의 목자시니 내게 부족함이 없으리로다'},
  {'ref': '잠 3:5-6', 'text': '너는 마음을 다하여 여호와를 신뢰하고 네 명철을 의지하지 말라 너는 범사에 그를 인정하라 그리하면 네 길을 지도하시리라'},
  {'ref': '롬 8:28', 'text': '우리가 알거니와 하나님을 사랑하는 자 곧 그의 뜻대로 부르심을 입은 자들에게는 모든 것이 합력하여 선을 이루느니라'},
  {'ref': '빌 4:13', 'text': '내게 능력 주시는 자 안에서 내가 모든 것을 할 수 있느니라'},
  {'ref': '수 1:9', 'text': '내가 네게 명령한 것이 아니냐 강하고 담대하라 두려워하지 말며 놀라지 말라 네가 어디로 가든지 네 하나님 여호와가 너와 함께 하느니라'},
  {'ref': '고전 13:4-5', 'text': '사랑은 오래 참고 사랑은 온유하며 시기하지 아니하며 사랑은 자랑하지 아니하며 교만하지 아니하며 무례히 행하지 아니하며'},
  {'ref': '엡 2:8-9', 'text': '너희는 그 은혜에 의하여 믿음으로 말미암아 구원을 받았으니 이것은 너희에게서 난 것이 아니요 하나님의 선물이라 행위에서 난 것이 아니니 이는 누구든지 자랑하지 못하게 함이라'},
  {'ref': '마 28:19-20', 'text': '그러므로 너희는 가서 모든 민족을 제자로 삼아 아버지와 아들과 성령의 이름으로 세례를 베풀고 내가 너희에게 분부한 모든 것을 가르쳐 지키게 하라'},
  {'ref': '시 119:105', 'text': '주의 말씀은 내 발에 등이요 내 길에 빛이니이다'},
  {'ref': '사 40:31', 'text': '오직 여호와를 앙망하는 자는 새 힘을 얻으리니 독수리가 날개치며 올라감 같을 것이요 달음박질하여도 곤비하지 아니하겠고 걸어가도 피곤하지 아니하리로다'},
  {'ref': '렘 29:11', 'text': '여호와의 말씀이니라 너희를 향한 나의 생각을 내가 아나니 평안이요 재앙이 아니니라 너희에게 미래와 희망을 주는 것이니라'},
];

class MemorizeScreen extends ConsumerStatefulWidget {
  const MemorizeScreen({super.key});

  @override
  ConsumerState<MemorizeScreen> createState() => _MemorizeScreenState();
}

class _MemorizeScreenState extends ConsumerState<MemorizeScreen> {
  String? _practiceRef;
  bool _revealed = false;
  final _inputCtrl = TextEditingController();
  bool _submitted = false;
  bool _correct = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _startPractice(String ref) {
    setState(() {
      _practiceRef = ref;
      _revealed = false;
      _submitted = false;
      _correct = false;
      _inputCtrl.clear();
    });
  }

  Future<void> _submit(String verseText) async {
    final input = _inputCtrl.text.trim();
    final isCorrect = _isSimilar(input, verseText);
    setState(() { _submitted = true; _correct = isCorrect; });

    if (isCorrect) {
      await ref.read(memoProvider.notifier).save(_practiceRef!, 'completed');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 암송 완료! +20 XP'), backgroundColor: AppTheme.success),
        );
      }
    }
  }

  bool _isSimilar(String input, String verse) {
    // Simple similarity check: remove spaces and compare key words
    final inputWords = input.replaceAll(' ', '').toLowerCase();
    final verseWords = verse.replaceAll(' ', '').toLowerCase();
    if (inputWords.isEmpty) return false;
    // Check if at least 70% of input characters match
    final matchLen = inputWords.length.clamp(0, verseWords.length);
    int matches = 0;
    for (int i = 0; i < matchLen; i++) {
      if (i < verseWords.length && inputWords[i] == verseWords[i]) matches++;
    }
    return matches / verseWords.length >= 0.7;
  }

  @override
  Widget build(BuildContext context) {
    final memoState = ref.watch(memoProvider);

    if (_practiceRef != null) {
      final verse = kMemorizationVerses.firstWhere(
        (v) => v['ref'] == _practiceRef,
        orElse: () => {'ref': '', 'text': ''},
      );
      return _PracticeView(
        verseRef: _practiceRef!,
        verseText: verse['text']!,
        revealed: _revealed,
        inputCtrl: _inputCtrl,
        submitted: _submitted,
        correct: _correct,
        onReveal: () => setState(() => _revealed = true),
        onSubmit: () => _submit(verse['text']!),
        onClose: () => setState(() => _practiceRef = null),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('말씀 암송')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              padding: const EdgeInsets.all(16),
              borderColor: AppTheme.gold.withOpacity(0.3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(value: '${memoState.values.where((s) => s == 'completed').length}', label: '완료', color: AppTheme.success),
                  _StatItem(value: '${memoState.values.where((s) => s == 'learning').length}', label: '학습 중', color: AppTheme.gold),
                  _StatItem(value: '${kMemorizationVerses.length - memoState.length}', label: '미시작', color: AppTheme.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...kMemorizationVerses.map((verse) {
              final status = memoState[verse['ref']!];
              final isCompleted = status == 'completed';
              final isLearning = status == 'learning';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  borderColor: isCompleted
                      ? AppTheme.success.withOpacity(0.4)
                      : isLearning
                          ? AppTheme.gold.withOpacity(0.4)
                          : AppTheme.border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            verse['ref']!,
                            style: TextStyle(
                              color: isCompleted ? AppTheme.success : AppTheme.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          if (isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.success.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text('✅ 완료', style: TextStyle(color: AppTheme.success, fontSize: 11)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        verse['text']!,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _startPractice(verse['ref']!),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: isCompleted ? null : AppTheme.purpleGradient,
                                  color: isCompleted ? AppTheme.bgCard2 : null,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    isCompleted ? '다시 연습' : '암송 연습',
                                    style: TextStyle(
                                      color: isCompleted ? AppTheme.textMuted : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (!isLearning && !isCompleted) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () async {
                                await ref.read(memoProvider.notifier).save(verse['ref']!, 'learning');
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('학습 중', style: TextStyle(color: AppTheme.gold, fontSize: 13)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PracticeView extends StatelessWidget {
  final String verseRef;
  final String verseText;
  final bool revealed;
  final TextEditingController inputCtrl;
  final bool submitted;
  final bool correct;
  final VoidCallback onReveal;
  final VoidCallback onSubmit;
  final VoidCallback onClose;

  const _PracticeView({
    required this.verseRef,
    required this.verseText,
    required this.revealed,
    required this.inputCtrl,
    required this.submitted,
    required this.correct,
    required this.onReveal,
    required this.onSubmit,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(verseRef),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: onClose),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('암송 연습', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
              const SizedBox(height: 8),
              Text(verseRef, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 20),
              if (!revealed) ...[
                const Text('구절을 암기해보세요 📖', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 16),
                TextField(
                  controller: inputCtrl,
                  maxLines: 4,
                  enabled: !submitted,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(hintText: '구절을 입력해보세요...'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: submitted ? null : onSubmit,
                        child: const Text('제출'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: onReveal,
                      child: const Text('구절 보기', style: TextStyle(color: AppTheme.textMuted)),
                    ),
                  ],
                ),
                if (submitted) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: correct ? AppTheme.success.withOpacity(0.15) : AppTheme.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: correct ? AppTheme.success : AppTheme.error),
                    ),
                    child: Text(
                      correct ? '🎉 훌륭해요! 정확하게 암송했습니다!' : '다시 시도해보세요. 정답은 아래를 확인하세요.',
                      style: TextStyle(color: correct ? AppTheme.success : AppTheme.error),
                    ),
                  ),
                ],
              ],
              if (revealed || submitted) ...[
                const SizedBox(height: 20),
                const Text('원문 구절:', style: TextStyle(color: AppTheme.textMuted)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  ),
                  child: Text(
                    verseText,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, height: 1.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      ],
    );
  }
}
