import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import Screen Stubs
import 'package:stardust/features/authentication/presentation/screens/login_screen.dart';
import 'package:stardust/features/authentication/presentation/screens/signup_screen.dart';
import 'package:stardust/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:stardust/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:stardust/features/sky_map/presentation/screens/sky_map_screen.dart';
import 'package:stardust/features/ar_observation/presentation/screens/ar_observation_screen.dart';
import 'package:stardust/features/cosmic_journal/presentation/screens/journal_screen.dart';
import 'package:stardust/features/settings/presentation/screens/settings_screen.dart';
import 'package:stardust/features/story_engine/presentation/screens/story_screen.dart';
import 'package:stardust/features/events_center/presentation/screens/events_screen.dart';
import 'package:stardust/features/observation_planner/presentation/screens/planner_screen.dart';
import 'package:stardust/features/space_news/presentation/screens/news_screen.dart';
import 'package:stardust/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:stardust/features/profile/presentation/screens/profile_screen.dart';
import 'package:stardust/features/guided_tour/presentation/screens/guided_sky_tour_screen.dart';
import 'package:stardust/features/sky_assistant/presentation/screens/sky_assistant_screen.dart';
import 'package:stardust/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:stardust/features/onboarding/presentation/screens/first_setup_screen.dart';
import 'package:stardust/core/providers/config_providers.dart';

import 'package:stardust/core/navigation/main_layout.dart';

// Global Key for navigator
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'shell',
);

class AuthRouteNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(hasCompletedSetupProvider);

  void setAuthenticated(bool value) {
    state = value;
  }
}

// False = guest/logged out, true = logged in.
final authStateProvider = NotifierProvider<AuthRouteNotifier, bool>(
  AuthRouteNotifier.new,
);

final routerProvider = Provider<GoRouter>((ref) {
  // Watch auth state to trigger redirect evaluations when user logs in/out
  final isLoggedIn = ref.watch(authStateProvider);
  final hasSeenOnboarding = ref.watch(hasSeenOnboardingProvider);
  final hasCompletedSetup = ref.watch(hasCompletedSetupProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/onboarding',
    redirect: (context, state) {
      final path = state.uri.path;
      if (!hasSeenOnboarding)
        return path == '/onboarding' ? null : '/onboarding';
      if (!hasCompletedSetup) return path == '/setup' ? null : '/setup';
      if (path == '/onboarding' || path == '/setup') return '/dashboard';
      final isGoingToAuth =
          state.uri.toString() == '/login' ||
          state.uri.toString() == '/signup' ||
          state.uri.toString() == '/forgot-password';

      if (!isLoggedIn) {
        // Force user to login if attempting access to protected dashboard
        return isGoingToAuth ? null : '/login';
      }

      // If logged in, don't allow visiting login screen again
      if (isGoingToAuth) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const FirstSetupScreen(),
      ),
      // Auth routes
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Shell Route for persistent Bottom Navigation Bar
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/sky-map',
            builder: (context, state) => const SkyMapScreen(),
          ),
          GoRoute(
            path: '/ar-observation',
            builder: (context, state) => const ArObservationScreen(),
          ),
          GoRoute(
            path: '/journal',
            builder: (context, state) => const JournalScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),

      // Sub-pages pushed over bottom bar
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/story',
        builder: (context, state) => const StoryScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/events',
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/planner',
        builder: (context, state) => const PlannerScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/news',
        builder: (context, state) => const NewsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/ask-the-sky',
        builder: (context, state) => const SkyAssistantScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/ai-chat',
        builder: (context, state) => const SkyAssistantScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/guided-tour',
        builder: (context, state) => const GuidedSkyTourScreen(),
      ),
    ],
  );
});
