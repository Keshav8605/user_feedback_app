import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/motion_utils.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/widgets/profile_menu.dart';
import '../bloc/feedback_flow_bloc.dart';

/// Confirmation screen shown after saving feedback, auto-redirecting after 3s.
class ThankYouPage extends StatefulWidget {
  /// Creates a [ThankYouPage].
  const ThankYouPage({super.key});

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _checkController;
  final ValueNotifier<int> _secondsLeft = ValueNotifier<int>(3);
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MotionUtils.isReduced(context)) {
        _checkController.value = 1.0;
      } else {
        _checkController.forward();
      }
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _secondsLeft.value - 1;
      if (next <= 0) {
        timer.cancel();
        _startAnother();
      } else {
        _secondsLeft.value = next;
      }
    });
  }

  void _startAnother() {
    _countdownTimer?.cancel();
    if (!mounted) return;
    context.read<FeedbackFlowBloc>().add(const FlowReset());
    context.goNamed(AppRoutes.userDetails);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _checkController.dispose();
    _secondsLeft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _startAnother();
      },
      child: AppScaffold(
        appBar: AppBar(
          title: const Text(AppStrings.thankYouTitle),
          automaticallyImplyLeading: false,
          actions: const [ProfileMenu()],
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SizedBox(
                  height: 112,
                  width: 112,
                  child: AnimatedBuilder(
                    animation: _checkController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _CheckmarkPainter(
                          progress: CurvedAnimation(
                            parent: _checkController,
                            curve: Curves.easeOutCubic,
                          ).value,
                          color: AppColors.success,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                AppStrings.thankYouHeadline,
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.thankYouMessage,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
              const SizedBox(height: AppSpacing.xl),
              ValueListenableBuilder<int>(
                valueListenable: _secondsLeft,
                builder: (context, seconds, _) {
                  return Text(
                    AppStrings.redirectingIn(seconds),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: AppStrings.submitAnother,
                onPressed: _startAnother,
              ).animate().fadeIn(duration: 400.ms, delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  _CheckmarkPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.14 * progress)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final circleProgress = (progress * 1.5).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57,
      6.28318 * circleProgress,
      false,
      strokePaint,
    );

    if (progress > 0.45) {
      final checkProgress = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      final p1 = Offset(size.width * 0.29, size.height * 0.52);
      final p2 = Offset(size.width * 0.44, size.height * 0.67);
      final p3 = Offset(size.width * 0.72, size.height * 0.36);

      final path = Path()..moveTo(p1.dx, p1.dy);
      if (checkProgress < 0.45) {
        final t = checkProgress / 0.45;
        path.lineTo(p1.dx + (p2.dx - p1.dx) * t, p1.dy + (p2.dy - p1.dy) * t);
      } else {
        final t = (checkProgress - 0.45) / 0.55;
        path
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p2.dx + (p3.dx - p2.dx) * t, p2.dy + (p3.dy - p2.dy) * t);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
