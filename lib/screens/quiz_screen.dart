import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/stats_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/chapter-quizzes.json');
      final data = jsonDecode(jsonStr);
      setState(() {
        _quizzes = data is List ? data : (data['quizzes'] ?? []);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('퀴즈', style: TextStyle(fontWeight: FontWeight.bold))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _quizzes.isEmpty
              ? const Center(child: Text('퀴즈가 없습니다'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _quizzes.length,
                  itemBuilder: (context, i) {
                    final quiz = _quizzes[i];
                    final title = quiz['title'] ?? '퀴즈 ${i + 1}';
                    final questions = quiz['questions'] as List? ?? [];

                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => _QuizPlayScreen(
                          title: title,
                          questions: List<Map<String, dynamic>>.from(questions),
                        )),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.primary]),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.quiz, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('${questions.length}문제', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.play_arrow_rounded, color: AppColors.primary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class _QuizPlayScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> questions;
  const _QuizPlayScreen({required this.title, required this.questions});

  @override
  State<_QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<_QuizPlayScreen> {
  int _current = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;

  Map<String, dynamic> get _question => widget.questions[_current];
  bool get _isLast => _current >= widget.questions.length - 1;

  void _answer(int index) {
    if (_answered) return;
    setState(() {
      _selected = index;
      _answered = true;
      if (index == (_question['answer'] as int? ?? 0)) {
        _score++;
      }
    });
  }

  void _next() {
    if (_isLast) {
      // Save result
      context.read<StatsProvider>().saveQuiz({
        'quizId': widget.title,
        'title': widget.title,
        'score': _score,
        'total': widget.questions.length,
        'completedAt': DateTime.now().toIso8601String(),
      });
      // Show result
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('퀴즈 완료! 🎉'),
          content: Text(
            '$_score / ${widget.questions.length} 정답\n+${_score * 5} 포인트',
            style: const TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // back to list
              },
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _current++;
        _selected = null;
        _answered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _question['options'] as List? ?? [];
    final correctIdx = _question['answer'] as int? ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_current + 1} / ${widget.questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress
            LinearProgressIndicator(
              value: (_current + 1) / widget.questions.length,
              backgroundColor: AppColors.card,
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 28),

            // Question
            Text(
              _question['question'] ?? '',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Options
            ...List.generate(options.length, (i) {
              final isCorrect = i == correctIdx;
              final isSelected = _selected == i;
              Color? bgColor;
              Color? borderColor;
              if (_answered) {
                if (isCorrect) {
                  bgColor = AppColors.success.withValues(alpha: 0.15);
                  borderColor = AppColors.success;
                } else if (isSelected) {
                  bgColor = AppColors.error.withValues(alpha: 0.15);
                  borderColor = AppColors.error;
                }
              }

              return GestureDetector(
                onTap: () => _answer(i),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgColor ?? (isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.card),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderColor ?? (isSelected ? AppColors.primary : Colors.transparent),
                    ),
                  ),
                  child: Text(options[i].toString(), style: const TextStyle(fontSize: 15)),
                ),
              );
            }),

            const Spacer(),
            if (_answered)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(_isLast ? '결과 보기' : '다음'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
