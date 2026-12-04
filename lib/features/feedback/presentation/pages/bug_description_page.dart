import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/step_progress_indicator.dart';
import '../../../auth/presentation/widgets/profile_menu.dart';
import '../bloc/feedback_flow_bloc.dart';

/// Step 2 of 3: Collects bug title and detailed description with live counters.
class BugDescriptionPage extends StatefulWidget {
  /// Creates a [BugDescriptionPage].
  const BugDescriptionPage({super.key});

  @override
  State<BugDescriptionPage> createState() => _BugDescriptionPageState();
}

class _BugDescriptionPageState extends State<BugDescriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _isValidNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    final draft = context.read<FeedbackFlowBloc>().state.bugDescription;
    _titleController.text = draft.bugTitle;
    _descriptionController.text = draft.bugDescription;

    _titleController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
    _revalidate();
  }

  void _onFieldChanged() {
    _revalidate();
    context.read<FeedbackFlowBloc>().add(
      BugDescriptionSubmitted(
        bugTitle: _titleController.text,
        bugDescription: _descriptionController.text,
      ),
    );
  }

  void _revalidate() {
    final valid =
        Validators.validateBugTitle(_titleController.text) == null &&
        Validators.validateBugDescription(_descriptionController.text) == null;
    if (_isValidNotifier.value != valid) {
      _isValidNotifier.value = valid;
    }
  }

  void _goNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.goNamed(AppRoutes.mediaCollection);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _isValidNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.goNamed(AppRoutes.userDetails);
      },
      child: AppScaffold(
        appBar: AppBar(
          title: const Text(AppStrings.bugDescriptionTitle),
          leading: BackButton(
            onPressed: () => context.goNamed(AppRoutes.userDetails),
          ),
          actions: const [ProfileMenu()],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressIndicator(currentStep: 2),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  AppStrings.bugDescriptionSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: AppRadius.lgBorder,
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.75),
                    ),
                  ),
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _titleController,
                        label: AppStrings.bugTitleLabel,
                        hint: AppStrings.bugTitleHint,
                        prefixIcon: Icons.title_rounded,
                        textInputAction: TextInputAction.next,
                        validator: Validators.validateBugTitle,
                      ).animate().fadeIn(duration: 320.ms, delay: 60.ms),
                      const SizedBox(height: AppSpacing.xs),
                      _CharCounter(
                        controller: _titleController,
                        maxLength: 100,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _descriptionController,
                        label: AppStrings.bugDetailsLabel,
                        hint: AppStrings.bugDetailsHint,
                        minLines: 5,
                        maxLines: 8,
                        keyboardType: TextInputType.multiline,
                        validator: Validators.validateBugDescription,
                      ).animate().fadeIn(duration: 320.ms, delay: 120.ms),
                      const SizedBox(height: AppSpacing.xs),
                      _CharCounter(
                        controller: _descriptionController,
                        maxLength: 1000,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: AppStrings.back,
                        variant: AppButtonVariant.outlined,
                        onPressed: () => context.goNamed(AppRoutes.userDetails),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _isValidNotifier,
                        builder: (context, isValid, _) {
                          return AppButton(
                            label: AppStrings.next,
                            onPressed: isValid ? _goNext : null,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharCounter extends StatelessWidget {
  const _CharCounter({required this.controller, required this.maxLength});

  final TextEditingController controller;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final count = value.text.trim().length;
        final overLimit = count > maxLength;
        return Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$count / $maxLength',
            style: theme.textTheme.labelMedium?.copyWith(
              color: overLimit
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
