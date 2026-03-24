import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/landing_screen.dart';
import '../screens/student/student_join_screen.dart';
import '../screens/student/student_home_screen.dart';
import '../screens/student/bible_screen.dart';
import '../screens/student/bible_reader_screen.dart';
import '../screens/student/quiz_screen.dart';
import '../screens/student/chat_screen.dart';
import '../screens/student/memorize_screen.dart';
import '../screens/student/leaderboard_screen.dart';
import '../screens/student/cards_screen.dart';
import '../screens/student/badges_screen.dart';
import '../screens/student/profile_screen.dart';
import '../screens/student/plans_screen.dart';
import '../screens/teacher/teacher_login_screen.dart';
import '../screens/teacher/teacher_dashboard_screen.dart';
import '../screens/teacher/teacher_quizzes_screen.dart';
import '../screens/teacher/teacher_assignments_screen.dart';
import '../screens/teacher/teacher_announcements_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.session != null;
      final isStudent = authState.session?.role == 'student';
      final isTeacher = authState.session?.role == 'teacher';
      final path = state.matchedLocation;

      if (path == '/splash') return null;
      if (!isLoggedIn &&
          path != '/' &&
          path != '/student/join' &&
          path != '/teacher/login') {
        return '/';
      }
      if (isStudent && path.startsWith('/teacher')) return '/student/home';
      if (isTeacher && path.startsWith('/student')) return '/teacher/dashboard';

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/', builder: (_, __) => const LandingScreen()),
      GoRoute(
          path: '/student/join', builder: (_, __) => const StudentJoinScreen()),
      GoRoute(
          path: '/student/home', builder: (_, __) => const StudentHomeScreen()),
      GoRoute(path: '/student/bible', builder: (_, __) => const BibleScreen()),
      GoRoute(
        path: '/student/bible/:book/:chapter',
        builder: (_, state) => BibleReaderScreen(
          bookNum: state.pathParameters['book']!,
          chapter: int.parse(state.pathParameters['chapter']!),
        ),
      ),
      GoRoute(path: '/student/quiz', builder: (_, __) => const QuizScreen()),
      GoRoute(path: '/student/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(
          path: '/student/memorize',
          builder: (_, __) => const MemorizeScreen()),
      GoRoute(
          path: '/student/leaderboard',
          builder: (_, __) => const LeaderboardScreen()),
      GoRoute(path: '/student/cards', builder: (_, __) => const CardsScreen()),
      GoRoute(
          path: '/student/badges', builder: (_, __) => const BadgesScreen()),
      GoRoute(
          path: '/student/profile',
          builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/student/plans', builder: (_, __) => const PlansScreen()),
      GoRoute(
          path: '/teacher/login',
          builder: (_, __) => const TeacherLoginScreen()),
      GoRoute(
          path: '/teacher/dashboard',
          builder: (_, __) => const TeacherDashboardScreen()),
      GoRoute(
          path: '/teacher/quizzes',
          builder: (_, __) => const TeacherQuizzesScreen()),
      GoRoute(
          path: '/teacher/assignments',
          builder: (_, __) => const TeacherAssignmentsScreen()),
      GoRoute(
          path: '/teacher/announcements',
          builder: (_, __) => const TeacherAnnouncementsScreen()),
    ],
  );
});
