import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../providers/student_provider.dart';
import '../../services/bible_service.dart';
import '../../widgets/glass_card.dart';

class BibleReaderScreen extends ConsumerStatefulWidget {
  final String bookNum;
  final int chapter;

  const BibleReaderScreen({super.key, required this.bookNum, required this.chapter});

  @override
  ConsumerState<BibleReaderScreen> createState() => _BibleReaderScreenState();
}

class _BibleReaderScreenState extends ConsumerState<BibleReaderScreen> {
  bool _quizVisible = false;
  int? _selectedAnswer;
  bool _answered = false;
  bool _marking = false;

  late List<String> _verses;
  late int _chapterCount;

  @override
  void initState() {
    super.initState();
    _verses = BibleService.getChapter(widget.bookNum, widget.chapter);
    _chapterCount = BibleService.getChapterCount(widget.bookNum);
  }

  Future<void> _markRead() async {
    if (_marking) return;
    setState(() => _marking = true);
    await ref.read(readingProgressProvider.notifier).markRead(widget.bookNum, widget.chapter);
    setState(() => _marking = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ 읽기 완료! +10 XP'),
          backgroundColor: AppTheme.success,
        ),
      );
      // Show quiz if available
      final quiz = BibleService.getChapterQuiz(widget.bookNum, widget.chapter);
      if (quiz != null) {
        setState(() { _quizVisible = true; _selectedAnswer = null; _answered = false; });
      }
    }
  }

  Future<void> _submitQuizAnswer(int answerIdx) async {
    if (_answered) return;
    final quiz = BibleService.getChapterQuiz(widget.bookNum, widget.chapter);
    if (quiz == null) return;
    setState(() { _selectedAnswer = answerIdx; _answered = true; });

    final isCorrect = answerIdx == quiz.answer;
    try {
      final api = ref.read(apiServiceProvider);
      await api.submitAutoQuizResult(
        title: '${quiz.bookName} ${quiz.chapter}장 퀴즈',
        reference: quiz.reference,
        question: quiz.question,
        options: quiz.options,
        studentAnswer: answerIdx,
        correctAnswer: quiz.answer,
        isCorrect: isCorrect,
      );
      if (isCorrect) {
        await ref.read(pointsNotifierProvider.notifier).add(10, reason: '퀴즈 정답');
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final book = BibleService.getBook(widget.bookNum);
    final readingProgress = ref.watch(readingProgressProvider);
    final isRead = readingProgress.contains('${widget.bookNum}-${widget.chapter}');
    final quiz = BibleService.getChapterQuiz(widget.bookNum, widget.chapter);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/student/bible'),
        ),
        title: Text('${book?.name ?? ''} ${widget.chapter}장'),
        actions: [
          if (widget.chapter > 1)
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => context.go('/student/bible/${widget.bookNum}/${widget.chapter - 1}'),
            ),
          if (widget.chapter < _chapterCount)
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => context.go('/student/bible/${widget.bookNum}/${widget.chapter + 1}'),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Verses
            ..._verses.asMap().entries.map((entry) {
              final verseNum = entry.key + 1;
              final text = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$verseNum',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),
            // Mark as read button
            if (!isRead)
              GradientButton(
                text: _marking ? '처리 중...' : '✅ 읽기 완료 (+10 XP)',
                loading: _marking,
                onPressed: _markRead,
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.success),
                    SizedBox(width: 8),
                    Text('읽기 완료', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            // Quiz section
            if (_quizVisible && quiz != null) ...[
              const SizedBox(height: 24),
              GlassCard(
                borderColor: AppTheme.gold.withOpacity(0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        const Text(
                          '장별 퀴즈',
                          style: TextStyle(
                            color: AppTheme.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Text(quiz.reference, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      quiz.question,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...quiz.options.asMap().entries.map((e) {
                      final idx = e.key;
                      final opt = e.value;
                      Color bg = AppTheme.bgCard2;
                      Color border = AppTheme.border;
                      if (_answered) {
                        if (idx == quiz.answer) {
                          bg = AppTheme.success.withOpacity(0.15);
                          border = AppTheme.success;
                        } else if (idx == _selectedAnswer) {
                          bg = AppTheme.error.withOpacity(0.15);
                          border = AppTheme.error;
                        }
                      } else if (idx == _selectedAnswer) {
                        bg = AppTheme.primary.withOpacity(0.15);
                        border = AppTheme.primary;
                      }
                      return GestureDetector(
                        onTap: () => _submitQuizAnswer(idx),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${['①', '②', '③', '④'][idx]} ',
                                style: TextStyle(color: border, fontWeight: FontWeight.bold),
                              ),
                              Expanded(
                                child: Text(opt, style: const TextStyle(color: AppTheme.textPrimary)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (_answered && quiz.explanation.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                        ),
                        child: Text(
                          '💡 ${quiz.explanation}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (isRead && quiz != null && !_quizVisible) ...[
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => setState(() { _quizVisible = true; _answered = false; _selectedAnswer = null; }),
                icon: const Text('🎯', style: TextStyle(fontSize: 16)),
                label: const Text('퀴즈 풀기'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.gold),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
