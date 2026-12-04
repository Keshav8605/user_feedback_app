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
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/step_progress_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/profile_menu.dart';
import '../../../export/presentation/bloc/export_bloc.dart';
import '../../../export/presentation/widgets/export_success_sheet.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/discard_dialog.dart';

/// Step 1 of 3: Collects or confirms reporter contact details.
class UserDetailsPage extends StatefulWidget {
  /// Creates a [UserDetailsPage].
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _isValidNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _prefillFields();
    _nameController.addListener(_revalidate);
    _emailController.addListener(_revalidate);
    _phoneController.addListener(_revalidate);
    _revalidate();
  }

  void _prefillFields() {
    final flowUser = context.read<FeedbackFlowBloc>().state.userDetails;
    if (flowUser.isNotEmpty) {
      _nameController.text = flowUser.name;
      _emailController.text = flowUser.email;
      _phoneController.text = flowUser.phone ?? '';
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      _nameController.text = authState.user.displayName ?? '';
      _emailController.text = authState.user.email;
    }
  }

  void _revalidate() {
    final valid =
        Validators.validateName(_nameController.text) == null &&
        Validators.validateEmail(_emailController.text) == null &&
        Validators.validateOptionalPhone(_phoneController.text) == null;
    if (_isValidNotifier.value != valid) {
      _isValidNotifier.value = valid;
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<FeedbackFlowBloc>().add(
      UserDetailsSubmitted(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      ),
    );
    context.goNamed(AppRoutes.bugDescription);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _isValidNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ExportBloc, ExportState>(
      listener: (context, exportState) {
        switch (exportState) {
          case ExportEmpty():
            AppSnackbar.showInfo(context, AppStrings.exportEmptyMessage);
          case ExportFailure(:final message):
            AppSnackbar.showError(context, message);
          case ExportSuccess():
            showExportSuccessSheet(context, exportState);
          case ExportIdle() || ExportInProgress():
            break;
        }
      },
      child: BlocSelector<FeedbackFlowBloc, FeedbackFlowState, bool>(
        selector: (state) => state.hasUnsavedProgress,
        builder: (context, hasUnsavedProgress) {
          return PopScope(
            canPop: !hasUnsavedProgress,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              final discard = await showDiscardChangesDialog(context);
              if (discard && context.mounted) {
                context.read<FeedbackFlowBloc>().add(const FlowReset());
                _prefillFields();
              }
            },
            child: AppScaffold(
              appBar: AppBar(
                title: const Text(AppStrings.userDetailsTitle),
                actions: [
                  BlocBuilder<ExportBloc, ExportState>(
                    builder: (context, exportState) {
                      final isExporting = exportState is ExportInProgress;
                      return IconButton.filledTonal(
                        tooltip: AppStrings.exportCsv,
                        onPressed: isExporting
                            ? null
                            : () => context.read<ExportBloc>().add(
                                const ExportRequested(),
                              ),
                        icon: isExporting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download_rounded, size: 20),
                      );
                    },
                  ),
                  const ProfileMenu(),
                ],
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
                      const StepProgressIndicator(currentStep: 1),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        AppStrings.userDetailsSubtitle,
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
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.75,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            AppTextField(
                              controller: _nameController,
                              label: AppStrings.fullNameLabel,
                              hint: AppStrings.fullNameHint,
                              prefixIcon: Icons.person_outline_rounded,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              validator: Validators.validateName,
                            ).animate().fadeIn(duration: 320.ms, delay: 60.ms),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: _emailController,
                              label: AppStrings.emailLabel,
                              hint: AppStrings.emailHint,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: Validators.validateEmail,
                            ).animate().fadeIn(duration: 320.ms, delay: 120.ms),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: _phoneController,
                              label: AppStrings.phoneLabel,
                              hint: AppStrings.phoneHint,
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [
                                AutofillHints.telephoneNumber,
                              ],
                              validator: Validators.validateOptionalPhone,
                            ).animate().fadeIn(duration: 320.ms, delay: 180.ms),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ValueListenableBuilder<bool>(
                        valueListenable: _isValidNotifier,
                        builder: (context, isValid, _) {
                          return AppButton(
                            label: AppStrings.next,
                            onPressed: isValid ? _submit : null,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
