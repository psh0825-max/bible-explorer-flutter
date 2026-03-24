import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/glass_card.dart';

class TeacherDashboardScreen extends ConsumerStatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  ConsumerState<TeacherDashboardScreen> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends ConsumerState<TeacherDashboardScreen> {
  List<ClassInfo> _classes = [];
  ClassInfo? _selectedClass;
  List<Student> _students = [];
  bool _loading = true;
  bool _creating = false;
  final _classNameCtrl = TextEditingController();
  final _churchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _classNameCtrl.dispose();
    _churchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiServiceProvider);
      final classes = await api.getClasses();
      setState(() { _classes = classes; _loading = false; });
      if (classes.isNotEmpty) _selectClass(classes.first);
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _selectClass(ClassInfo cls) async {
    setState(() { _selectedClass = cls; _students = []; });
    try {
      final api = ref.read(apiServiceProvider);
      final students = await api.getClassStudents(cls.inviteCode);
      setState(() => _students = students);
    } catch (_) {}
  }

  Future<void> _createClass() async {
    final name = _classNameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _creating = true);
    try {
      final api = ref.read(apiServiceProvider);
      final cls = await api.createClass(name, _churchCtrl.text.trim());
      _classNameCtrl.clear();
      _churchCtrl.clear();
      setState(() { _classes.insert(0, cls); _creating = false; });
      _selectClass(cls);
    } catch (e) {
      setState(() => _creating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('오류: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('새 클래스 만들기', style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _classNameCtrl,
              decoration: const InputDecoration(labelText: '클래스 이름'),
              style: const TextStyle(color: AppTheme.textPrimary),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _churchCtrl,
              decoration: const InputDecoration(labelText: '교회 이름 (선택)'),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _createClass();
            },
            child: const Text('만들기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;

    return Scaffold(
      appBar: AppBar(
        title: const Text('선생님 대시보드'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('클래스 만들기', style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : _classes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🏫', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 16),
                        const Text('아직 클래스가 없습니다', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _showCreateDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('클래스 만들기'),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Welcome
                      Text(
                        '안녕하세요, ${session?.name ?? ''}님! 👋',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 16),
                      // Class selector
                      if (_classes.length > 1) ...[
                        const Text('클래스 선택', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _classes.map((cls) => GestureDetector(
                              onTap: () => _selectClass(cls),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: _selectedClass?.id == cls.id ? AppTheme.primary : AppTheme.bgCard,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: _selectedClass?.id == cls.id ? AppTheme.primary : AppTheme.border),
                                ),
                                child: Text(cls.name, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                              ),
                            )).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Class info card
                      if (_selectedClass != null) ...[
                        GlassCard(
                          borderColor: AppTheme.gold.withOpacity(0.3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_selectedClass!.name,
                                            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                                        if (_selectedClass!.churchName != null)
                                          Text(_selectedClass!.churchName!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.gold.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      _selectedClass!.inviteCode,
                                      style: const TextStyle(
                                        color: AppTheme.gold,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        letterSpacing: 3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('초대 코드: ${_selectedClass!.inviteCode}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Quick actions
                        Row(
                          children: [
                            Expanded(child: _ActionBtn(icon: '🎯', label: '퀴즈 관리', onTap: () => context.go('/teacher/quizzes'))),
                            const SizedBox(width: 10),
                            Expanded(child: _ActionBtn(icon: '📋', label: '과제 관리', onTap: () => context.go('/teacher/assignments'))),
                            const SizedBox(width: 10),
                            Expanded(child: _ActionBtn(icon: '📢', label: '공지 관리', onTap: () => context.go('/teacher/announcements'))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Students
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('학생 목록', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('${_students.length}명', style: const TextStyle(color: AppTheme.textMuted)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _students.isEmpty
                            ? const GlassCard(
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text('아직 학생이 없습니다', style: TextStyle(color: AppTheme.textMuted)),
                                  ),
                                ),
                              )
                            : Column(
                                children: _students.map((s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36, height: 36,
                                          decoration: BoxDecoration(
                                            color: AppTheme.primary.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Center(child: Text('👤', style: TextStyle(fontSize: 18))),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(s.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                                              Text('Lv.${s.level} · ${s.totalPoints} XP · ${s.chaptersRead}장 읽음',
                                                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )).toList(),
                              ),
                      ],
                    ],
                  ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
