import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/google_logo.dart';

/// Animated Google Sign-In screen for authenticating the device owner.
class LoginPage extends StatelessWidget {
  /// Creates a [LoginPage].
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailureState) {
          AppSnackbar.showError(context, state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return AppScaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.xl * 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      _HeroIllustration(colorScheme: colorScheme),
                      Column(
                        children: [
                          Text(
                                AppStrings.appName,
                                style: theme.textTheme.displaySmall,
                                textAlign: TextAlign.center,
                              )
                              .animate()
                              .fadeIn(duration: 450.ms, delay: 120.ms)
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOut,
                              ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                                AppStrings.appTagline,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              )
                              .animate()
                              .fadeIn(duration: 450.ms, delay: 220.ms)
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOut,
                              ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: AppRadius.fullBorder,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 16,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  AppStrings.authOwnerNotice,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                                label: AppStrings.continueWithGoogle,
                                variant: AppButtonVariant.outlined,
                                isLoading: isLoading,
                                icon: const GoogleLogo(),
                                onPressed: () {
                                  context.read<AuthBloc>().add(
                                    const AuthSignInRequested(),
                                  );
                                },
                              )
                              .animate()
                              .fadeIn(duration: 450.ms, delay: 380.ms)
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOut,
                              ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      width: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
                height: 176,
                width: 176,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.22),
                      AppColors.secondary.withValues(alpha: 0.16),
                    ],
                  ),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.05, 1.05),
                duration: 2400.ms,
                curve: Curves.easeInOut,
              ),
          Container(
                height: 112,
                width: 112,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.xl.let(BorderRadius.circular),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, AppColors.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.32),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.bug_report_rounded,
                  size: 56,
                  color: Colors.white,
                ),
              )
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
        ],
      ),
    );
  }
}

extension on double {
  T let<T>(T Function(double value) transform) => transform(this);
}
