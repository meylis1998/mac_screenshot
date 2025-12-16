import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

class CaptureButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? hotkey;
  final VoidCallback onPressed;
  final bool isLoading;

  const CaptureButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.hotkey,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return MacosListTile(
      leading: MacosIcon(
        icon,
        size: 32,
        color: MacosTheme.of(context).primaryColor,
      ),
      title: Text(
        title,
        style: MacosTheme.of(context).typography.headline,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style: MacosTheme.of(context).typography.subheadline.copyWith(
                  color: MacosColors.systemGrayColor,
                ),
          ),
          if (hotkey != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: MacosColors.systemGrayColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                hotkey!,
                style: MacosTheme.of(context).typography.caption1.copyWith(
                      color: MacosColors.systemGrayColor,
                      fontFamily: 'SF Mono',
                    ),
              ),
            ),
          ],
        ],
      ),
      onClick: isLoading ? null : onPressed,
    );
  }
}

class CaptureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? hotkey;
  final VoidCallback onPressed;
  final bool isLoading;

  const CaptureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.hotkey,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MacosTheme.brightnessOf(context) == Brightness.dark
              ? const Color(0xFF2D2D2D)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: MacosColors.systemGrayColor.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const ProgressCircle()
            else
              MacosIcon(
                icon,
                size: 48,
                color: MacosTheme.of(context).primaryColor,
              ),
            const SizedBox(height: 12),
            Text(
              title,
              style: MacosTheme.of(context).typography.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: MacosTheme.of(context).typography.caption1.copyWith(
                    color: MacosColors.systemGrayColor,
                  ),
              textAlign: TextAlign.center,
            ),
            if (hotkey != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MacosColors.systemGrayColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hotkey!,
                  style: MacosTheme.of(context).typography.caption2.copyWith(
                        fontFamily: 'SF Mono',
                        color: MacosColors.systemGrayColor,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
