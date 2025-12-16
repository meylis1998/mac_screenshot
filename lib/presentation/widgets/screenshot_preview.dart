import 'dart:io';

import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../../domain/entities/screenshot.dart';

class ScreenshotPreview extends StatelessWidget {
  final Screenshot screenshot;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;
  final VoidCallback? onOpen;

  const ScreenshotPreview({
    super.key,
    required this.screenshot,
    this.onCopy,
    this.onDelete,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MacosTheme.brightnessOf(context) == Brightness.dark
            ? const Color(0xFF2D2D2D)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MacosColors.systemGrayColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(11)),
              child: _buildImage(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getCaptureTypeName(screenshot.captureType),
                  style: MacosTheme.of(context).typography.headline,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(screenshot.capturedAt),
                  style: MacosTheme.of(context).typography.caption1.copyWith(
                        color: MacosColors.systemGrayColor,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (onOpen != null)
                      PushButton(
                        controlSize: ControlSize.small,
                        onPressed: onOpen,
                        child: const Text('Open'),
                      ),
                    const SizedBox(width: 8),
                    if (onCopy != null)
                      PushButton(
                        controlSize: ControlSize.small,
                        secondary: true,
                        onPressed: onCopy,
                        child: const Text('Copy'),
                      ),
                    const Spacer(),
                    if (onDelete != null)
                      MacosIconButton(
                        icon: const MacosIcon(
                          Icons.delete_outline,
                          color: MacosColors.systemRedColor,
                        ),
                        onPressed: onDelete,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final file = File(screenshot.filePath);
    if (!file.existsSync()) {
      return Container(
        color: MacosColors.systemGrayColor.withValues(alpha: 0.1),
        child: const Center(
          child: MacosIcon(
            Icons.image_not_supported_outlined,
            size: 48,
            color: MacosColors.systemGrayColor,
          ),
        ),
      );
    }

    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: MacosColors.systemGrayColor.withValues(alpha: 0.1),
          child: const Center(
            child: MacosIcon(
              Icons.broken_image_outlined,
              size: 48,
              color: MacosColors.systemGrayColor,
            ),
          ),
        );
      },
    );
  }

  String _getCaptureTypeName(CaptureType type) {
    switch (type) {
      case CaptureType.fullScreen:
        return 'Full Screen';
      case CaptureType.window:
        return 'Window';
      case CaptureType.region:
        return 'Region';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes} min ago';
    } else if (diff.inDays < 1) {
      return '${diff.inHours} hours ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
