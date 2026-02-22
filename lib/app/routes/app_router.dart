import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/route_names.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/auth/presentation/pages/role_selection_screen.dart';
import '../../features/billing/presentation/pages/wallet_screen.dart';
import '../../features/chat/presentation/pages/chat_screen.dart';
import '../../features/discovery/domain/entities/host_entity.dart';
import '../../features/discovery/presentation/pages/host_profile_edit_screen.dart';
import '../../features/discovery/presentation/pages/host_profile_screen.dart';
import '../../features/discovery/presentation/pages/hosts_list_screen.dart';
import '../widgets/placeholder_screen.dart';

/// Splash screen shown while AuthBloc checks the session.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Role-based shell for callers — holds the bottom nav.
class _CallerShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _CallerShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.call_outlined), label: 'Calls'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

/// Role-based shell for hosts — holds the bottom nav.
class _HostShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _HostShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.call_outlined), label: 'Calls'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Earnings'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    refreshListenable: _GoRouterRefreshStream(authBloc.stream),

    // ─── REDIRECT (role-based guard) ──────────────────────────────────────
    redirect: (context, state) {
      final authState = authBloc.state;
      final location = state.uri.toString();

      final isAuthRoute = location.startsWith('/login') ||
          location.startsWith('/register') ||
          location.startsWith('/role-selection') ||
          location.startsWith('/forgot-password');

      if (authState is AuthLoading || authState is AuthInitial) {
        return RouteNames.splash;
      }

      if (authState is AuthUnauthenticated) {
        return isAuthRoute ? null : RouteNames.login;
      }

      if (authState is AuthAuthenticated) {
        if (location == RouteNames.splash ||
            location == RouteNames.login ||
            location == RouteNames.register) {
          return authState.user.isCaller
              ? RouteNames.callerShell
              : RouteNames.hostShell;
        }
      }

      return null; // no redirect
    },

    routes: [
      // ─── SPLASH ─────────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const _SplashScreen(),
      ),

      // ─── SHARED DETAILS ─────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.hostDetail,
        builder: (_, state) {
          final hostId = state.pathParameters['hostId'] ?? '';
          final extra = state.extra as HostEntity?;
          return HostProfileScreen(hostId: hostId, initialHost: extra);
        },
      ),

      // ─── AUTH ────────────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.roleSelection,
        builder: (_, __) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, state) {
          final role = state.extra as String? ?? AppConstants.roleCaller;
          return RegisterScreen(role: role);
        },
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, __) => const PlaceholderScreen(
            title: 'Forgot Password', icon: Icons.lock_reset),
      ),

      // ─── CALLER SHELL ────────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => _CallerShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerHome}',
              builder: (_, __) => const HostsListScreen(),
            ),
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerDiscovery}',
              builder: (_, __) => const HostsListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerChat}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Chat List', icon: Icons.chat),
              routes: [
                GoRoute(
                  path: RouteNames.chatDetail,
                  builder: (context, state) {
                    final chatId = state.pathParameters['chatId'] ?? '';
                    final hostName = state.uri.queryParameters['hostName'] ?? 'Host';
                    return ChatScreen(sessionId: chatId, hostName: hostName);
                  },
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerCall}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Caller Calls', icon: Icons.call),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerWallet}',
              builder: (_, __) => const WalletScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.callerShell}/${RouteNames.callerProfile}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Caller Profile', icon: Icons.person),
            ),
          ]),
        ],
      ),

      // ─── HOST SHELL ──────────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => _HostShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.hostShell}/${RouteNames.hostDashboard}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Host Dashboard', icon: Icons.dashboard),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.hostShell}/${RouteNames.hostChat}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Host Chat', icon: Icons.chat),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.hostShell}/${RouteNames.hostCall}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Host Calls', icon: Icons.call),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.hostShell}/${RouteNames.hostEarnings}',
              builder: (_, __) => const PlaceholderScreen(
                  title: 'Earnings', icon: Icons.bar_chart),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '${RouteNames.hostShell}/${RouteNames.hostProfile}',
              builder: (_, __) {
                // In a real app, we'd get the current host from the auth state
                // For now, using a mock host for the edit screen
                const mockHost = HostEntity(
                  id: 'me',
                  name: 'My Host Profile',
                  bio: 'Update your bio here...',
                  audioRate: 50,
                  videoRate: 100,
                  messageRate: 10,
                  availability: HostAvailability.online,
                  isInCall: false,
                  rating: 5.0,
                  totalReviews: 0,
                  tags: [],
                );
                return const HostProfileEditScreen(host: mockHost);
              },
            ),
          ]),
        ],
      ),
    ],
  );
}

// ─── Helper: make GoRouter reactive to AuthBloc ──────────────────────────────
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
