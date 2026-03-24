import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';

class TeacherQuizzesScreen extends ConsumerStatefulWidget {
  const TeacherQuizzesScreen({super.key});

  @override
  ConsumerState<TeacherQuizzesScreen> createState() => _TeacherQuizzesState();
}

class _TeacherQuizzesState extends ConsumerState<TeacherQuizzesScreen> {
  List<Quiz> _quizzes = [];
  bool _loading = true;
  final _titleCtrl = TextEditingController();
  final List<_QData> _newQuestions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final quizzes = await api.getQuizzes();
      setState(() { _quizzes = quizzes; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    if (_titleCtrl.text.trim().isEmpty || _newQuestions.isEmpty) return;
    final questions = _newQuestions
        .where((q) => q.question.isNotEmpty && q.options.every((o) => o.isNotEmpty))
        .map((q) => QuizQuestion(question: q.question, options: q.options, answer: q.answer))
        .toList();
    if (questions.isEmpty) return;
    try {
      final api = ref.read(apiServiceProvider);
      await api.createQuiz(_titleCtrl.text.trim(), questions);
      _titleCtrl.clear();
      _newQuestions.clear();
      await _load();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('오류: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _delete(String quizId) async {
    try {
      final api = ref.read(apiServiceProvider);
      await api.deleteQuiz(quizId);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('삭제 오류: $e'), backgroundColor: AppTheme.error),
      );
    }
  }

  void _showCreateSheet() {
    _newQuestions.clear();
    _newQuestions.add(_QData());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.5,
          builder: (_, scroll) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.all(20),
              children: [
                const Text('새 퀴즈 만들기', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: '퀴즈 제목'),
                  style: const TextStyle(color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 20),
                ..._newQuestions.asMap().entries.map((e) => _QuestionEditor(
                  index: e.key,
                  data: e.value,
                  onChanged: () => setModal(() {}),
                )),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => setModal(() => _newQuestions.add(_QData())),
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.primary),
                  label: const Text('문제 추가', style: TextStyle(color: AppTheme.primary)),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _create,
                        child: const Text('퀴즈 만들기'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('퀴즈 관리')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('퀴즈 만들기', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : _quizzes.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🎯', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 16),
                        Text('아직 퀴즈가 없습니다', style: TextStyle(color: AppTheme.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _quizzes.length,
                    itemBuilder: (ctx, i) {
                      final q = _quizzes[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(q.title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                    Text('${q.questions.length}문제', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                onPressed: () => _delete(q.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class _QData {
  String question = '';
  List<String> options = ['', '', '', ''];
  int answer = 0;
}

class _QuestionEditor extends StatelessWidget {
  final int index;
  final _QData data;
  final VoidCallback onChanged;

  const _QuestionEditor({required this.index, required this.data, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('문제 ${index + 1}', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: data.question,
            onChanged: (v) { data.question = v; onChanged(); },
            decoration: const InputDecoration(hintText: '문제를 입력하세요'),
            style: const TextStyle(color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          ...List.generate(4, (i) => Row(
            children: [
              Radio<int>(
                value: i,
                groupValue: data.answer,
                onChanged: (v) { if (v != null) { data.answer = v; onChanged(); } },
                activeColor: AppTheme.primary,
              ),
              Expanded(
                child: TextFormField(
                  initialValue: data.options[i],
                  onChanged: (v) { data.options[i] = v; onChanged(); },
                  decoration: InputDecoration(hintText: '선택지 ${i + 1}'),
                  style: const TextStyle(color: AppTheme.textPrimary),
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }
}
