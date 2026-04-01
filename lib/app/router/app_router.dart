import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/appearance_settings_screen.dart';
import '../../features/settings/screens/account_settings_screen.dart';
import '../../features/settings/screens/notification_settings_screen.dart';
import '../../features/settings/screens/privacy_settings_screen.dart';
import '../../features/settings/screens/sessions_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/user_profile_screen.dart';
import '../../features/room_info/screens/room_info_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/media/screens/media_viewer_screen.dart';
import '../../features/spaces/screens/create_room_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(authStatusProvider);
  final onboardingDone = ref.watch(onboardingDoneProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final path = state.uri.path;
      final isSplash = path == '/splash';
      final isAuth = path.startsWith('/auth');
      final isOnboarding = path == '/onboarding';

      if (authStatus == AuthStatus.unknown) {
        return isSplash ? null : '/splash';
      }

      if (authStatus == AuthStatus.unauthenticated) {
        if (!onboardingDone && !isOnboarding) return '/onboarding';
        if (isAuth || isOnboarding) return null;
        return '/auth/login';
      }

      if (authStatus == AuthStatus.authenticated) {
        if (isSplash || isAuth || isOnboarding) return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, __) => const RegisterScreen(),
      ),

      // ── Main app ─────────────────────────────────────────
      ShellRoute(
        builder: (_, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),

      // ── Chat ─────────────────────────────────────────────
      GoRoute(
        path: '/chat/:roomId',
        pageBuilder: (_, state) {
          final roomId = state.pathParameters['roomId']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ChatScreen(roomId: roomId),
            transitionsBuilder: (_, animation, __, child) {
              return SlideTransition(
                position: Tween(
                  begin: const Offset(1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              );
            },
          );
        },
      ),

      // ── Room Info ────────────────────────────────────────
      GoRoute(
        path: '/room-info/:roomId',
        builder: (_, state) =>
            RoomInfoScreen(roomId: state.pathParameters['roomId']!),
      ),

      // ── User Profile ─────────────────────────────────────
      GoRoute(
        path: '/user/:userId',
        builder: (_, state) =>
            UserProfileScreen(userId: state.pathParameters['userId']!),
      ),

      // ── Search ───────────────────────────────────────────
      GoRoute(
        path: '/search',
        builder: (_, __) => const SearchScreen(),
      ),

      // ── Create room ──────────────────────────────────────
      GoRoute(
        path: '/create-room',
        builder: (_, __) => const CreateRoomScreen(),
      ),

      // ── Settings ─────────────────────────────────────────
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'appearance',
            builder: (_, __) => const AppearanceSettingsScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, __) => const NotificationSettingsScreen(),
          ),
          GoRoute(
            path: 'privacy',
            builder: (_, __) => const PrivacySettingsScreen(),
          ),
          GoRoute(
            path: 'account',
            builder: (_, __) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: 'sessions',
            builder: (_, __) => const SessionsScreen(),
          ),
        ],
      ),

      // ── Profile ──────────────────────────────────────────
      GoRoute(
        path: '/profile',
        builder: (_, __) => const ProfileScreen(),
      ),

      // ── Media viewer ─────────────────────────────────────
      GoRoute(
        path: '/media',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return MediaViewerScreen(
            url: extra?['url'] as String? ?? '',
            title: extra?['title'] as String?,
          );
        },
      ),
    ],
  );
});
