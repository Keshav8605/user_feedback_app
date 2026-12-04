import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/motion_utils.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/step_progress_indicator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/profile_menu.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/discard_dialog.dart';
import '../widgets/empty_media_placeholder.dart';
import '../widgets/media_picker_helper.dart';
import '../widgets/media_preview_dialog.dart';
import '../widgets/media_thumbnail_card.dart';

/// Step 3 of 3: Optional media attachment (images/videos) and submission.
class MediaCollectionPage extends StatefulWidget {
  /// Creates a [MediaCollectionPage].
  const MediaCollectionPage({super.key});

  @override
  State<MediaCollectionPage> createState() => _MediaCollectionPageState();
}

class _MediaCollectionPageState extends State<MediaCollectionPage> {
  final MediaPickerHelper _pickerHelper = MediaPickerHelper();

  Future<void> _handleAddMedia() async {
    final items = await _pickerHelper.pickMedia(context);
    if (!mounted || items.isEmpty) return;
    final bloc = context.read<FeedbackFlowBloc>();
    for (final item in items) {
      bloc.add(MediaAdded(item));
    }
  }

  void _submitFeedback() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) return;
    HapticFeedback.mediumImpact();

    context.read<FeedbackFlowBloc>().add(
      FeedbackSubmitted(
        ownerUid: authState.user.uid,
        ownerDisplayName:
            authState.user.displayName ?? AppStrings.defaultUserName,
        ownerEmail: authState.user.email,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<FeedbackFlowBloc, FeedbackFlowState>(
      listener: (context, state) {
        if (state.status == FeedbackFlowStatus.failure &&
            state.failureMessage != null) {
          AppSnackbar.showError(context, state.failureMessage!);
        } else if (state.status == FeedbackFlowStatus.success) {
          context.goNamed(AppRoutes.thankYou);
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == FeedbackFlowStatus.submitting;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || isSubmitting) return;
            if (state.hasUnsavedProgress) {
              final discard = await showDiscardChangesDialog(context);
              if (discard && context.mounted) {
                context.goNamed(AppRoutes.bugDescription);
              }
            } else {
              context.goNamed(AppRoutes.bugDescription);
            }
          },
          child: AppScaffold(
            appBar: AppBar(
              title: const Text(AppStrings.mediaCollectionTitle),
              leading: BackButton(
                onPressed: isSubmitting
                    ? null
                    : () => context.goNamed(AppRoutes.bugDescription),
              ),
              actions: const [ProfileMenu()],
            ),
            body: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgressIndicator(currentStep: 3),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.mediaCollectionSubtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.mediaLimitsHint(
                      kMaxMediaAttachments,
                      kMaxMediaSizeMb,
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: state.mediaList.isEmpty
                        ? EmptyMediaPlaceholder(onAdd: _handleAddMedia)
                        : GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: AppSpacing.sm,
                                  mainAxisSpacing: AppSpacing.sm,
                                ),
                            itemCount: state.mediaList.length,
                            itemBuilder: (context, index) {
                              final item = state.mediaList[index];
                              final card = MediaThumbnailCard(
                                item: item,
                                onTap: () =>
                                    showMediaPreviewDialog(context, item),
                                onRemove: () {
                                  HapticFeedback.selectionClick();
                                  context.read<FeedbackFlowBloc>().add(
                                    MediaRemoved(item.id),
                                  );
                                },
                              );
                              if (MotionUtils.isReduced(context)) return card;
                              return card
                                  .animate()
                                  .fadeIn(
                                    duration: 240.ms,
                                    delay: (index * 45).ms,
                                  )
                                  .scale(
                                    begin: const Offset(0.92, 0.92),
                                    curve: Curves.easeOutBack,
                                  );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: AppStrings.addMedia,
                    variant: AppButtonVariant.outlined,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    onPressed: isSubmitting ? null : _handleAddMedia,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.submitFeedback,
                    isLoading: isSubmitting,
                    onPressed: _submitFeedback,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
