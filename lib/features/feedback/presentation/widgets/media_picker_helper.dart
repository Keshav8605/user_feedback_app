import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/media_type.dart';
import '../bloc/feedback_flow_bloc.dart';
import 'media_picker_sheet.dart';

/// Handles runtime media permissions and picking images/videos into [PendingMediaItem]s.
class MediaPickerHelper {
  /// Creates a [MediaPickerHelper].
  MediaPickerHelper({ImagePicker? picker, Uuid? uuid})
    : _picker = picker ?? ImagePicker(),
      _uuid = uuid ?? const Uuid();

  final ImagePicker _picker;
  final Uuid _uuid;

  /// Prompts the user for a media source, checks permissions, and returns picked items.
  Future<List<PendingMediaItem>> pickMedia(BuildContext context) async {
    final option = await showMediaPickerSheet(context);
    if (option == null || !context.mounted) return const [];

    final granted = await _ensurePermission(context, option);
    if (!granted) return const [];

    final items = <PendingMediaItem>[];
    switch (option) {
      case MediaPickOption.imageGallery:
        final files = await _picker.pickMultiImage(imageQuality: 85);
        for (final file in files) {
          items.add(await _toPendingItem(file, MediaType.image));
        }
      case MediaPickOption.imageCamera:
        final file = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (file != null) {
          items.add(await _toPendingItem(file, MediaType.image));
        }
      case MediaPickOption.videoGallery:
        final file = await _picker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          items.add(await _toPendingItem(file, MediaType.video));
        }
      case MediaPickOption.videoCamera:
        final file = await _picker.pickVideo(
          source: ImageSource.camera,
          maxDuration: const Duration(minutes: 2),
        );
        if (file != null) {
          items.add(await _toPendingItem(file, MediaType.video));
        }
    }
    return items;
  }

  Future<PendingMediaItem> _toPendingItem(XFile file, MediaType type) async {
    final sizeBytes = await File(file.path).length();
    final fallbackMime = type == MediaType.video ? 'video/mp4' : 'image/jpeg';
    return PendingMediaItem(
      id: _uuid.v4(),
      filePath: file.path,
      fileName: p.basename(file.path),
      mimeType: file.mimeType ?? fallbackMime,
      mediaType: type,
      sizeBytes: sizeBytes,
    );
  }

  Future<bool> _ensurePermission(
    BuildContext context,
    MediaPickOption option,
  ) async {
    final permission = switch (option) {
      MediaPickOption.imageCamera ||
      MediaPickOption.videoCamera => Permission.camera,
      MediaPickOption.imageGallery ||
      MediaPickOption.videoGallery => Permission.photos,
    };

    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    status = await permission.request();
    if (status.isGranted || status.isLimited) return true;

    if (Platform.isAndroid && permission == Permission.photos) {
      final storage = await Permission.storage.request();
      if (storage.isGranted) return true;
    }

    if (context.mounted) {
      _showPermissionDeniedDialog(context);
    }
    return false;
  }

  void _showPermissionDeniedDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.mediaCollectionTitle),
        content: const Text(AppStrings.permissionDenied),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              openAppSettings();
            },
            child: const Text(AppStrings.openSettings),
          ),
        ],
      ),
    );
  }
}
