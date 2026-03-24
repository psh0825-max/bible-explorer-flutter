import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/student_provider.dart';
import '../../widgets/glass_card.dart';

class TeacherAssignmentsScreen extends ConsumerStatefulWidget {
  const TeacherAssignmentsScreen({super.key});

  @override
  ConsumerState<TeacherAssignmentsScreen> createState() => _TeacherAssignmentsState();
}

class _TeacherAssignmentsState extends ConsumerState<TeacherAssignmentsScreen> {
  List<Assignment> _assignments = [];
  bool _loading = true;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _type = 'reading';
  final _dueDateCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _dueDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final assignments = await api.getAssignments();
      setState(() { _assignments = assignments; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty) return;
    try {
      final api = ref.read(apiServiceProvider);
      await api.createAssignment(
        type: _type,
        content: {'title': title, 'description': desc},
        dueDate: _dueDateCtrl.text.trim().isEmpty ? null : _dueDateCtrl.text.trim(),
      );
      _titleCtrl.clear();
      _descCtrl.clear();
      _dueDateCtrl.clear();
      await _load();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('오류: $e'), backgroundColor: AppTheme.error),
      );
    }
  }

  Future<void> _delete(String id) async {
    try {
      final api = ref.read(apiServiceProvider);
      await api.deleteAssignment(id);
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('삭제 오류: $e'), backgroundColor: AppTheme.error),
      );
    }
  }

  void _showCreateSheet() {
    _type = 'reading';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('새 과제 만들기', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: '과제 제목'),
                style: const TextStyle(color: AppTheme.textPrimary),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: '설명'),
                style: const TextStyle(color: AppTheme.textPrimary),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: '과제 유형'),
                items: const [
                  DropdownMenuItem(value: 'reading', child: Text('성경 읽기')),
                  DropdownMenuItem(value: 'quiz', child: Text('퀴즈')),
                  DropdownMenuItem(value: 'memorization', child: Text('암송')),
                  DropdownMenuItem(value: 'reflection', child: Text('묵상')),
                ],
                onChanged: (v) => setModal(() => _type = v ?? _type),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _dueDateCtrl,
                decoration: const InputDecoration(labelText: '마감일 (선택, YYYY-MM-DD)'),
                style: const TextStyle(color: AppTheme.textPrimary),
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _create, child: const Text('과제 만들기')),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const typeLabels = {
      'reading': '📖 성경 읽기',
      'quiz': '🎯 퀴즈',
      'memorization': '📝 암송',
      'reflection': '💭 묵상',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('과제 관리')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('과제 만들기', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : _assignments.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('📋', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 16),
                        Text('아직 과제가 없습니다', style: TextStyle(color: AppTheme.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _assignments.length,
                    itemBuilder: (ctx, i) {
                      final a = _assignments[i];
                      final title = a.content['title'] as String? ?? '과제';
                      final desc = a.content['description'] as String? ?? '';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                    if (desc.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(desc, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12), maxLines: 2),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(typeLabels[a.type] ?? a.type, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                    if (a.dueDate != null)
                                      Text('마감: ${a.dueDate}', style: const TextStyle(color: AppTheme.warning, fontSize: 11)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppTheme.error),
                                onPressed: () => _delete(a.id),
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
