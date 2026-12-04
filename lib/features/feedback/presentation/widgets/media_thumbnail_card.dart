import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/media_type.dart';
import '../bloc/feedback_flow_bloc.dart';

/// Grid thumbnail tile for an attached image or video with remove and preview.
class MediaThumbnailCard extends StatelessWidget {
  /// Creates a [MediaThumbnailCard].
  const MediaThumbnailCard({
    required this.item,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  /// Media attachment metadata.
  final PendingMediaItem item;

  /// Invoked when the user taps the tile to preview.
  final VoidCallback onTap;

  /// Invoked when the user taps the remove button.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isVideo = item.mediaType == MediaType.video;

    return Stack(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdBorder,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdBorder,
              border: Border.all(color: colorScheme.outline),
              color: colorScheme.surfaceContainerHighest,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isVideo)
                  Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.videocam_rounded,
                      size: 36,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Image.file(
                    File(item.filePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (isVideo)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: AppSpacing.xxs,
          right: AppSpacing.xxs,
          child: Semantics(
            label: AppStrings.removeMediaSemantics(item.fileName),
            button: true,
            child: InkWell(
              onTap: onRemove,
              borderRadius: AppRadius.fullBorder,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xxs),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
