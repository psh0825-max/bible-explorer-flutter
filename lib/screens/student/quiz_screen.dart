import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/student_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/bottom_nav.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizzes = ref.watch(quizzesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('퀴즈')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: quizzes.when(
          data: (list) => list.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🎯', style: TextStyle(fontSize: 48)),
                      SizedBox(height: 16),
                      Text('아직 퀴즈가 없습니다',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                      SizedBox(height: 8),
                      Text('선생님이 퀴즈를 만들면 여기에 표시됩니다',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (ctx, i) => _QuizCard(quiz: list[i]),
                ),
          loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
          error: (_, __) => const Center(
            child: Text('퀴즈를 불러올 수 없습니다', style: TextStyle(color: AppTheme.textMuted)),
          ),
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentIndex: 2),
    );
  }
}

class _QuizCard extends ConsumerStatefulWidget {
  final Quiz quiz;
  const _QuizCard({required this.quiz});

  @override
  ConsumerState<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends ConsumerState<_QuizCard> {
  bool _expanded = false;
  int _currentQ = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  bool _completed = false;

  void _start() => setState(() { _expanded = true; _currentQ = 0; _score = 0; _selected = null; _answered = false; _completed = false; });

  Future<void> _answer(int idx) async {
    if (_answered) return;
    final correct = widget.quiz.questions[_currentQ].answer;
    setState(() { _selected = idx; _answered = true; if (idx == correct) _score++; });
  }

  Future<void> _next() async {
    if (_currentQ < widget.quiz.questions.length - 1) {
      setState(() { _currentQ++; _selected = null; _answered = false; });
    } else {
      setState(() => _completed = true);
      // Submit result
      try {
        final api = ref.read(apiServiceProvider);
        await api.submitQuizResult(widget.quiz.id, _score, widget.quiz.questions.length);
        await StorageService.saveQuizResult(widget.quiz.id, _score, widget.quiz.questions.length);
        await ref.read(pointsNotifierProvider.notifier).add(_score * 5, reason: '퀴즈 완료');
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = widget.quiz;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_expanded) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(quiz.title,
                            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('${quiz.questions.length}문제',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _start,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.purpleGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('시작', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ] else if (_completed) ...[
              Center(
                child: Column(
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(
                      '$_score / ${quiz.questions.length}',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.gold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _score == quiz.questions.length ? '완벽해요!' : _score >= quiz.questions.length ~/ 2 ? '잘 했어요!' : '다시 도전해보세요!',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text('+${_score * 5} XP 획득!', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.border),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('닫기', style: TextStyle(color: AppTheme.textSecondary)),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Quiz question
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_currentQ + 1} / ${quiz.questions.length}',
                      style: const TextStyle(color: AppTheme.textMuted)),
                  Text(quiz.title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentQ + 1) / quiz.questions.length,
                  backgroundColor: AppTheme.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                quiz.questions[_currentQ].question,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ...quiz.questions[_currentQ].options.asMap().entries.map((e) {
                final idx = e.key;
                final opt = e.value;
                final correct = quiz.questions[_currentQ].answer;
                Color bg = AppTheme.bgCard2;
                Color border = AppTheme.border;
                if (_answered) {
                  if (idx == correct) { bg = AppTheme.success.withOpacity(0.15); border = AppTheme.success; }
                  else if (idx == _selected) { bg = AppTheme.error.withOpacity(0.15); border = AppTheme.error; }
                } else if (idx == _selected) { bg = AppTheme.primary.withOpacity(0.15); border = AppTheme.primary; }
                return GestureDetector(
                  onTap: () => _answer(idx),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
                    child: Row(children: [
                      Text('${['①','②','③','④'][idx]} ', style: TextStyle(color: border, fontWeight: FontWeight.bold)),
                      Expanded(child: Text(opt, style: const TextStyle(color: AppTheme.textPrimary))),
                    ]),
                  ),
                );
              }),
              if (_answered) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    child: Text(_currentQ < quiz.questions.length - 1 ? '다음 문제' : '결과 보기'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
