import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/media_type.dart';
import '../bloc/feedback_flow_bloc.dart';

/// Opens a preview dialog for an attached image or video.
Future<void> showMediaPreviewDialog(
  BuildContext context,
  PendingMediaItem item,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => _MediaPreviewDialog(item: item),
  );
}

class _MediaPreviewDialog extends StatefulWidget {
  const _MediaPreviewDialog({required this.item});

  final PendingMediaItem item;

  @override
  State<_MediaPreviewDialog> createState() => _MediaPreviewDialogState();
}

class _MediaPreviewDialogState extends State<_MediaPreviewDialog> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.mediaType == MediaType.video) {
      final controller = VideoPlayerController.file(File(widget.item.filePath));
      _controller = controller;
      unawaited(
        controller.initialize().then((_) {
          if (!mounted) return;
          setState(() => _isInitialized = true);
          unawaited(controller.play());
        }),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.item.mediaType == MediaType.video;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(widget.item.fileName, overflow: TextOverflow.ellipsis),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: isVideo
                ? _buildVideoBody()
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: InteractiveViewer(
                      child: Image.file(
                        File(widget.item.filePath),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoBody() {
    final controller = _controller;
    if (controller == null || !_isInitialized) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xxl),
        child: CircularProgressIndicator(),
      );
    }
    return AspectRatio(
      aspectRatio: controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(controller),
          VideoProgressIndicator(controller, allowScrubbing: true),
          Center(
            child: IconButton.filled(
              onPressed: () {
                setState(() {
                  controller.value.isPlaying
                      ? unawaited(controller.pause())
                      : unawaited(controller.play());
                });
              },
              icon: Icon(
                controller.value.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
