import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/glass_card.dart';

class StudentJoinScreen extends ConsumerStatefulWidget {
  const StudentJoinScreen({super.key});

  @override
  ConsumerState<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends ConsumerState<StudentJoinScreen> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final name = _nameCtrl.text.trim();
    final code = _codeCtrl.text.trim().toUpperCase();
    if (name.isEmpty || code.isEmpty) {
      setState(() => _error = '이름과 초대 코드를 입력해주세요');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.studentJoin(code, name);
      final student = data['student'] as Map<String, dynamic>? ?? data;
      final session = UserSession(
        id: student['id'] as String,
        name: student['name'] as String,
        role: 'student',
        classId: student['classId'] as String?,
        classCode: student['classCode'] as String? ?? code,
        className: student['className'] as String?,
        churchName: student['churchName'] as String?,
      );
      await ref.read(authProvider.notifier).setSession(session);
      if (mounted) context.go('/student/home');
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (e) {
      setState(() { _error = '연결 오류가 발생했습니다'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.cosmicGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 24),
                const Text('🎒', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 16),
                const Text(
                  '클래스 참여',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '선생님이 알려준 초대 코드로 참여하세요',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 40),
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: '이름',
                          hintText: '내 이름을 입력하세요',
                          prefixIcon: Icon(Icons.person_outline, color: AppTheme.textMuted),
                        ),
                        style: const TextStyle(color: AppTheme.textPrimary),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _codeCtrl,
                        decoration: const InputDecoration(
                          labelText: '초대 코드',
                          hintText: 'ABC123',
                          prefixIcon: Icon(Icons.key_outlined, color: AppTheme.textMuted),
                        ),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          letterSpacing: 4,
                          fontWeight: FontWeight.bold,
                        ),
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _join(),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.error, size: 16),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 13))),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: GradientButton(
                          text: '참여하기',
                          loading: _loading,
                          onPressed: _join,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
