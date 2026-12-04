import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'core/widgets/app_button.dart';
import 'core/widgets/app_scaffold.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _bootstrapApp();
}

Future<void> _bootstrapApp() async {
  try {
    await Firebase.initializeApp();
    await configureDependencies();

    final authBloc = getIt<AuthBloc>()..add(const AuthStarted());
    final appRouter = AppRouter(authBloc);

    runApp(FeedbackApp(authBloc: authBloc, appRouter: appRouter));
  } catch (e, st) {
    appLogger.e('App startup failed', error: e, stackTrace: st);
    runApp(StartupErrorApp(errorMessage: e.toString(), onRetry: _bootstrapApp));
  }
}

/// Root widget configuring [BlocProvider], [AppTheme], and [MaterialApp.router].
class FeedbackApp extends StatelessWidget {
  /// Creates a [FeedbackApp].
  const FeedbackApp({
    required this.authBloc,
    required this.appRouter,
    super.key,
  });

  /// Application-wide authentication BLoC.
  final AuthBloc authBloc;

  /// Application router bound to [authBloc].
  final AppRouter appRouter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: authBloc,
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        // Explicit per Phase 1 spec.
        // ignore: avoid_redundant_argument_values
        themeMode: ThemeMode.system,
        routerConfig: appRouter.router,
      ),
    );
  }
}

/// Fallback UI displayed when Firebase or DI initialization fails at startup.
class StartupErrorApp extends StatelessWidget {
  /// Creates a [StartupErrorApp].
  const StartupErrorApp({
    required this.errorMessage,
    required this.onRetry,
    super.key,
  });

  /// Human-readable error message from startup failure.
  final String errorMessage;

  /// Callback invoked when the user taps Retry.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // ignore: avoid_redundant_argument_values
      themeMode: ThemeMode.system,
      home: AppScaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: AppTheme.light.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.startupErrorTitle,
                style: AppTheme.light.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage,
                style: AppTheme.light.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: AppStrings.retry, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
