import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/glass_card.dart';

class TeacherLoginScreen extends ConsumerStatefulWidget {
  const TeacherLoginScreen({super.key});

  @override
  ConsumerState<TeacherLoginScreen> createState() => _TeacherLoginScreenState();
}

class _TeacherLoginScreenState extends ConsumerState<TeacherLoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _churchCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    _churchCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = '이메일과 비밀번호를 입력해주세요');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.login(email, pass);
      final user = data['user'] as Map<String, dynamic>;
      final session = UserSession(
        id: user['id'] as String,
        name: user['name'] as String,
        email: user['email'] as String?,
        role: user['role'] as String? ?? 'teacher',
        churchName: user['church_name'] as String?,
      );
      await ref.read(authProvider.notifier).setSession(session);
      if (mounted) context.go('/teacher/dashboard');
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      setState(() { _error = '연결 오류가 발생했습니다'; _loading = false; });
    }
  }

  Future<void> _register() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final name = _nameCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty || name.isEmpty) {
      setState(() => _error = '모든 필드를 입력해주세요');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.register(email, pass, name, _churchCtrl.text.trim());
      final user = data['user'] as Map<String, dynamic>;
      final session = UserSession(
        id: user['id'] as String,
        name: user['name'] as String,
        email: user['email'] as String?,
        role: 'teacher',
        churchName: user['church_name'] as String?,
      );
      await ref.read(authProvider.notifier).setSession(session);
      if (mounted) context.go('/teacher/dashboard');
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (_) {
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
                const SizedBox(height: 20),
                const Text('👨‍🏫', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                const Text(
                  '선생님 포털',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  padding: const EdgeInsets.all(0),
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tab,
                        indicatorColor: AppTheme.gold,
                        labelColor: AppTheme.gold,
                        unselectedLabelColor: AppTheme.textMuted,
                        tabs: const [Tab(text: '로그인'), Tab(text: '회원가입')],
                        onTap: (_) => setState(() => _error = null),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: TabBarView(
                          controller: _tab,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            // Login
                            Column(
                              children: [
                                TextField(
                                  controller: _emailCtrl,
                                  decoration: const InputDecoration(labelText: '이메일', prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _passCtrl,
                                  decoration: const InputDecoration(labelText: '비밀번호', prefixIcon: Icon(Icons.lock_outline, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  obscureText: true,
                                  onSubmitted: (_) => _login(),
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  _ErrorBox(error: _error!),
                                ],
                                const SizedBox(height: 20),
                                SizedBox(width: double.infinity, child: GradientButton(text: '로그인', loading: _loading, onPressed: _login)),
                              ],
                            ),
                            // Register
                            Column(
                              children: [
                                TextField(
                                  controller: _nameCtrl,
                                  decoration: const InputDecoration(labelText: '이름', prefixIcon: Icon(Icons.person_outline, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _emailCtrl,
                                  decoration: const InputDecoration(labelText: '이메일', prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _passCtrl,
                                  decoration: const InputDecoration(labelText: '비밀번호', prefixIcon: Icon(Icons.lock_outline, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  obscureText: true,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _churchCtrl,
                                  decoration: const InputDecoration(labelText: '교회 이름 (선택)', prefixIcon: Icon(Icons.church_outlined, color: AppTheme.textMuted)),
                                  style: const TextStyle(color: AppTheme.textPrimary),
                                  onSubmitted: (_) => _register(),
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  _ErrorBox(error: _error!),
                                ],
                                const SizedBox(height: 20),
                                SizedBox(width: double.infinity, child: GradientButton(text: '회원가입', loading: _loading, onPressed: _register, gradient: AppTheme.goldGradient)),
                              ],
                            ),
                          ],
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

class _ErrorBox extends StatelessWidget {
  final String error;
  const _ErrorBox({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Expanded(child: Text(error, style: const TextStyle(color: AppTheme.error, fontSize: 13))),
        ],
      ),
    );
  }
}
