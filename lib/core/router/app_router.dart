import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/export/presentation/bloc/export_bloc.dart';
import '../../features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import '../../features/feedback/presentation/pages/pages.dart';
import '../di/injection.dart';
import 'app_routes.dart';

/// Bridges a [Stream] to a [ChangeNotifier] for [GoRouter.refreshListenable].
class GoRouterRefreshStream extends ChangeNotifier {
  /// Creates a [GoRouterRefreshStream] listening to [stream].
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

/// Builds the application [GoRouter] with auth redirect guards and transitions.
class AppRouter {
  /// Creates an [AppRouter] bound to [authBloc].
  AppRouter(this._authBloc) {
    _refreshListenable = GoRouterRefreshStream(_authBloc.stream);
    router = GoRouter(
      initialLocation: AppRoutes.loginPath,
      refreshListenable: _refreshListenable,
      redirect: _handleRedirect,
      routes: [
        GoRoute(
          name: AppRoutes.login,
          path: AppRoutes.loginPath,
          pageBuilder: (context, state) =>
              _fadeSlidePage(key: state.pageKey, child: const LoginPage()),
        ),
        ShellRoute(
          builder: (context, state, child) => MultiBlocProvider(
            providers: [
              BlocProvider<FeedbackFlowBloc>(
                create: (_) => getIt<FeedbackFlowBloc>(),
              ),
              BlocProvider<ExportBloc>(create: (_) => getIt<ExportBloc>()),
            ],
            child: child,
          ),
          routes: [
            GoRoute(
              name: AppRoutes.userDetails,
              path: AppRoutes.userDetailsPath,
              pageBuilder: (context, state) => _fadeSlidePage(
                key: state.pageKey,
                child: const UserDetailsPage(),
              ),
            ),
            GoRoute(
              name: AppRoutes.bugDescription,
              path: AppRoutes.bugDescriptionPath,
              pageBuilder: (context, state) => _fadeSlidePage(
                key: state.pageKey,
                child: const BugDescriptionPage(),
              ),
            ),
            GoRoute(
              name: AppRoutes.mediaCollection,
              path: AppRoutes.mediaCollectionPath,
              pageBuilder: (context, state) => _fadeSlidePage(
                key: state.pageKey,
                child: const MediaCollectionPage(),
              ),
            ),
            GoRoute(
              name: AppRoutes.thankYou,
              path: AppRoutes.thankYouPath,
              pageBuilder: (context, state) => _fadeSlidePage(
                key: state.pageKey,
                child: const ThankYouPage(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  final AuthBloc _authBloc;
  late final GoRouterRefreshStream _refreshListenable;

  /// Configured [GoRouter] instance.
  late final GoRouter router;

  String? _handleRedirect(BuildContext context, GoRouterState state) {
    final authState = _authBloc.state;
    final isLoggedIn = authState is Authenticated;
    final isOnLogin = state.matchedLocation == AppRoutes.loginPath;

    if (!isLoggedIn && !isOnLogin) {
      return AppRoutes.loginPath;
    }
    if (isLoggedIn && isOnLogin) {
      return AppRoutes.userDetailsPath;
    }
    return null;
  }

  CustomTransitionPage<void> _fadeSlidePage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Disposes the underlying stream listener.
  void dispose() {
    _refreshListenable.dispose();
  }
}
