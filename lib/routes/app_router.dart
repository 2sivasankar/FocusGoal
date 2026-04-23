//app_routes.dart
import 'package:go_router/go_router.dart';

import '../presentation/screens/auth/signin/signin_page.dart';
import '../presentation/screens/auth/signup/signup_page.dart';
import '../presentation/screens/auth/homepage/home_page.dart';
import '../presentation/layouts/main_layout.dart';
import '../presentation/screens/auth/streaks/streaks_page.dart';
import '../presentation/screens/auth/progress/overall_progress_page.dart';
import '../presentation/screens/auth/progress/subject_page.dart';
import '../presentation/screens/auth/target/target_page.dart';
import '../../data/models/project_model.dart';
import '../presentation/screens/auth/Aiflashcards/Ai_generate_flashcard_page.dart';

import '../presentation/screens/auth/flashcards/flashcard_page.dart';
import '../presentation/screens/auth/settings/settings_page.dart';
import '../presentation/screens/auth/settings/edit_profile_page.dart';
import '../presentation/screens/auth/settings/change_password_page.dart';
import '../presentation/screens/auth/settings/forgot_password_page.dart';
import '../presentation/screens/auth/screentime/web/screentime_web.dart';
import '../presentation/screens/auth/masterplan/master_plan_page.dart';

final GoRouter appRouter = GoRouter(
  redirect: (context, state) {
    // final user = FirebaseAuth.instance.currentUser;

    // If NOT logged in → Only allow signin/signup pages

    // final isLoggingIn =
    //     state.matchedLocation == '/signin' ||
    //     state.matchedLocation == '/signup' ||
    //     state.matchedLocation == '/forgot-password';

    // if (user == null && !isLoggingIn) {
    //   return '/signin';
    // }

    // // If logged in → Prevent visiting signin/signup again
    // if (user != null && isLoggingIn) {
    //   return '/home';
    // }

    return null; // No redirect
  },
  initialLocation: '/home',

  routes: [
    GoRoute(path: '/signin', builder: (context, state) => const SigninPage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainLayout(mainContent: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/streak',
          builder: (context, state) => const StreaksPage(),
        ),
        GoRoute(
          path: '/projects',
          builder: (context, state) => const OverallProgressPage(),
        ),
        GoRoute(
          path: '/projects/subjects',
          builder: (context, state) {
            final project = state.extra as ProjectModel;
            return SubjectPage(project: project);
          },
        ),

        GoRoute(
          path: '/target',
          builder: (context, state) => const TargetPage(),
        ),
        GoRoute(
          path: '/flashcard',
          builder: (context, state) => const FlashCardPage(),
        ),
        GoRoute(
          path: '/aiflashcard',
          builder: (context, state) => const AIGenerateFlashcardsPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsPage(),
        ),
        GoRoute(
          path: '/edit-profile',
          builder: (context, state) => const EditProfilePage(),
        ),
        GoRoute(
          path: '/change-password',
          builder: (context, state) => const ChangePasswordPage(),
        ),
        GoRoute(
          path: '/web-screentime',
          builder: (context, state) => const ScreenTimeWebPage(),
        ),
        GoRoute(
          path: '/master-plan',
          builder: (context, state) => const MasterPlanPage(),
        ),
      ],
    ),
  ],
);
