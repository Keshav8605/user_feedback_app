import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';

/// Selected media source option from the picker bottom sheet.
enum MediaPickOption {
  /// Pick one or more images from gallery.
  imageGallery,

  /// Capture a photo with the camera.
  imageCamera,

  /// Pick a video from gallery.
  videoGallery,

  /// Record a video with the camera.
  videoCamera,
}

/// Shows a modal bottom sheet for choosing how to attach media.
Future<MediaPickOption?> showMediaPickerSheet(BuildContext context) {
  return showModalBottomSheet<MediaPickOption>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text(AppStrings.pickImageGallery),
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(MediaPickOption.imageGallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text(AppStrings.takePhotoCamera),
                onTap: () =>
                    Navigator.of(sheetContext).pop(MediaPickOption.imageCamera),
              ),
              ListTile(
                leading: const Icon(Icons.video_library_outlined),
                title: const Text(AppStrings.pickVideoGallery),
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(MediaPickOption.videoGallery),
              ),
              ListTile(
                leading: const Icon(Icons.videocam_outlined),
                title: const Text(AppStrings.recordVideoCamera),
                onTap: () =>
                    Navigator.of(sheetContext).pop(MediaPickOption.videoCamera),
              ),
            ],
          ),
        ),
      );
    },
  );
}
