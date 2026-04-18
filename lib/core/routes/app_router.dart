import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/auth_landing_screen.dart';
import '../../data/models/models.dart';
import '../../features/home/home_screen.dart';
import '../../features/animals/animal_library_screen.dart';
import '../../features/animals/animal_detail_screen.dart';
import '../../features/news/news_screen.dart';
import '../../features/news/news_detail_screen.dart';
import '../../features/reports/report_list_screen.dart';
import '../../features/reports/report_detail_screen.dart';
import '../../features/reports/add_report_screen.dart';
import '../../features/community/community_screen.dart';
import '../../features/community/leaderboard_screen.dart';
import '../../features/quiz/quiz_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/favorites_screen.dart';
import '../../features/profile/report_history_screen.dart';
import '../../features/animals/add_animal_screen.dart';
import '../../features/achievements/achievements_screen.dart';
import '../../features/contribution/contribution_screen.dart';
import '../../features/admin/admin_shell.dart';
import '../../shared/widgets/main_shell.dart';
import '../../features/auth/admin_login_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/news/add_news_screen.dart';
import '../../features/news/activity_checklist_screen.dart';
import '../../features/animals/animal_search_screen.dart';
import '../../features/news/news_search_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/auth',
  routes: [
    GoRoute(
      path: '/animal-search',
      name: 'animal_search',
      builder: (context, state) => const AnimalSearchScreen(),
    ),

    GoRoute(
      path: '/news-search',
      name: 'news_search',
      builder: (context, state) => const NewsSearchScreen(),
    ),

    GoRoute(
      path: '/auth',
      name: 'auth_landing',
      builder: (context, state) {
        final showLogout = state.uri.queryParameters['logout'] == 'true';
        return AuthLandingScreen(showLogout: showLogout);
      },
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),

    // --- Main User App Shell ---
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/favorites',
          name: 'favorites',
          builder: (context, state) => const FavoritesScreen(),
        ),
        GoRoute(
          path: '/notifications',
          name: 'notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),

    // --- Animals ---
    GoRoute(
      path: '/animals',
      name: 'animals',
      builder: (context, state) => const AnimalLibraryScreen(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          name: 'animal_detail',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '0';
            return AnimalDetailScreen(animalId: id);
          },
        ),
        GoRoute(
          path: 'add',
          name: 'add_animal',
          builder: (context, state) => AddAnimalScreen(animal: state.extra as Animal?),
        ),
      ],
    ),

    // --- News ---
    GoRoute(
      path: '/news',
      name: 'news',
      builder: (context, state) => const NewsScreen(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          name: 'news_detail',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '0';
            return NewsDetailScreen(newsId: id);
          },
        ),
        GoRoute(
          path: 'add',
          name: 'add_news',
          builder: (context, state) => const AddNewsScreen(),
        ),
        GoRoute(
          path: 'checklist',
          name: 'activity_checklist',
          builder: (context, state) => const ActivityChecklistScreen(),
        ),
      ],
    ),

    // --- Reports ---
    GoRoute(
      path: '/reports',
      name: 'reports',
      builder: (context, state) => const ReportListScreen(),
      routes: [
        GoRoute(
          path: 'detail/:id',
          name: 'report_detail',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '0';
            return ReportDetailScreen(reportId: id);
          },
        ),
        GoRoute(
          path: 'add',
          name: 'add_report',
          builder: (context, state) => const AddReportScreen(),
        ),
      ],
    ),

    // --- Community ---
    GoRoute(
      path: '/community',
      name: 'community',
      builder: (context, state) => const CommunityScreen(),
      routes: [
        GoRoute(
          path: 'leaderboard',
          name: 'leaderboard',
          builder: (context, state) => const LeaderboardScreen(),
        ),
      ],
    ),

    // --- Quiz ---
    GoRoute(
      path: '/quiz',
      name: 'quiz',
      builder: (context, state) => const QuizScreen(),
    ),

    // --- Profile sub-pages ---
    GoRoute(
      path: '/profile/history',
      name: 'report_history',
      builder: (context, state) => const ReportHistoryScreen(),
    ),

    // --- Achievements ---
    GoRoute(
      path: '/achievements',
      name: 'achievements',
      builder: (context, state) => const AchievementsScreen(),
    ),

    // --- Contribution ---
    GoRoute(
      path: '/contribution',
      name: 'contribution',
      builder: (context, state) => const ContributionScreen(),
    ),

    // --- Admin ---
    GoRoute(
      path: '/admin/login',
      name: 'admin_login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin',
      name: 'admin',
      builder: (context, state) => const AdminShell(),
    ),
  ],
);


