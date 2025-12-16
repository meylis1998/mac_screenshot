import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';

import '../../services/hotkey_service.dart';
import '../blocs/screenshot/screenshot_bloc.dart';
import '../blocs/screenshot/screenshot_event.dart';
import '../blocs/screenshot/screenshot_state.dart';
import '../blocs/settings/settings_bloc.dart';
import '../blocs/settings/settings_event.dart';
import '../blocs/settings/settings_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HotkeyService _hotkeyService = HotkeyService();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _setupHotkeys();
    context.read<SettingsBloc>().add(const LoadSettings());
    context.read<ScreenshotBloc>().add(const LoadScreenshotHistory());
  }

  void _setupHotkeys() {
    _hotkeyService.setCallback((action) {
      final screenshotBloc = context.read<ScreenshotBloc>();
      switch (action) {
        case HotkeyAction.captureFullScreen:
          screenshotBloc.add(const CaptureFullScreenRequested());
          break;
        case HotkeyAction.captureWindow:
          screenshotBloc.add(const CaptureWindowRequested());
          break;
        case HotkeyAction.captureRegion:
          screenshotBloc.add(const CaptureRegionRequested());
          break;
      }
    });
    _hotkeyService.registerDefaultHotkeys();
  }

  @override
  void dispose() {
    _hotkeyService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScreenshotBloc, ScreenshotState>(
      listener: (context, state) {
        if (state.status == ScreenshotStatus.captured ||
            state.status == ScreenshotStatus.copied) {
          _showSuccessNotification(context);
        } else if (state.status == ScreenshotStatus.error) {
          _showErrorNotification(context, state.errorMessage);
        }
      },
      child: MacosWindow(
        sidebar: Sidebar(
          minWidth: 200,
          builder: (context, scrollController) {
            return SidebarItems(
              currentIndex: _selectedIndex,
              onChanged: (index) => setState(() => _selectedIndex = index),
              items: const [
                SidebarItem(
                  leading: MacosIcon(CupertinoIcons.camera),
                  label: Text('Capture'),
                ),
                SidebarItem(
                  leading: MacosIcon(CupertinoIcons.time),
                  label: Text('History'),
                ),
                SidebarItem(
                  leading: MacosIcon(CupertinoIcons.gear),
                  label: Text('Settings'),
                ),
              ],
            );
          },
          bottom: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'v1.0.0',
              style: TextStyle(
                fontSize: 11,
                color: MacosColors.systemGrayColor,
              ),
            ),
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: const [
            _CaptureView(),
            _HistoryView(),
            _SettingsView(),
          ],
        ),
      ),
    );
  }

  void _showSuccessNotification(BuildContext context) {
    // Brief visual feedback without blocking dialog
  }

  void _showErrorNotification(BuildContext context, String? message) {
    showMacosAlertDialog(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: const MacosIcon(
          CupertinoIcons.xmark_circle,
          size: 56,
          color: MacosColors.systemRedColor,
        ),
        title: const Text('Error'),
        message: Text(message ?? 'An error occurred'),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ),
    );
  }
}

class _CaptureView extends StatelessWidget {
  const _CaptureView();

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return MacosScaffold(
      toolBar: const ToolBar(
        title: Text('Capture'),
        titleWidth: 150,
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return BlocBuilder<ScreenshotBloc, ScreenshotState>(
              builder: (context, state) {
                final isCapturing = state.status == ScreenshotStatus.capturing;

                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Main capture buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _CaptureOption(
                              icon: CupertinoIcons.rectangle_on_rectangle,
                              label: 'Full Screen',
                              shortcut: '⌘⇧3',
                              isLoading: isCapturing,
                              onTap: () => context
                                  .read<ScreenshotBloc>()
                                  .add(const CaptureFullScreenRequested()),
                            ),
                            const SizedBox(width: 24),
                            _CaptureOption(
                              icon: CupertinoIcons.app,
                              label: 'Window',
                              shortcut: '⌘⇧5',
                              isLoading: isCapturing,
                              onTap: () => context
                                  .read<ScreenshotBloc>()
                                  .add(const CaptureWindowRequested()),
                            ),
                            const SizedBox(width: 24),
                            _CaptureOption(
                              icon: CupertinoIcons.crop,
                              label: 'Selection',
                              shortcut: '⌘⇧4',
                              isLoading: isCapturing,
                              onTap: () => context
                                  .read<ScreenshotBloc>()
                                  .add(const CaptureRegionRequested()),
                            ),
                          ],
                        ),

                        const SizedBox(height: 48),

                        // Status indicator
                        if (state.status == ScreenshotStatus.captured ||
                            state.status == ScreenshotStatus.copied)
                          _SuccessIndicator(
                            screenshot: state.lastScreenshot,
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _CaptureOption extends StatefulWidget {
  final IconData icon;
  final String label;
  final String shortcut;
  final bool isLoading;
  final VoidCallback onTap;

  const _CaptureOption({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<_CaptureOption> createState() => _CaptureOptionState();
}

class _CaptureOptionState extends State<_CaptureOption> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 120,
          height: 140,
          decoration: BoxDecoration(
            color: _isHovered
                ? (isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? (isDark ? Colors.white.withOpacity(0.15) : Colors.black.withOpacity(0.1))
                  : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _isHovered
                      ? MacosTheme.of(context).primaryColor
                      : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: widget.isLoading
                    ? const Center(child: ProgressCircle(radius: 10))
                    : Icon(
                        widget.icon,
                        size: 24,
                        color: _isHovered
                            ? Colors.white
                            : (isDark ? Colors.white70 : Colors.black54),
                      ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.shortcut,
                style: TextStyle(
                  fontSize: 11,
                  color: MacosColors.systemGrayColor,
                  fontFamily: '.SF NS Text',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessIndicator extends StatelessWidget {
  final dynamic screenshot;

  const _SuccessIndicator({this.screenshot});

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MacosColors.systemGreenColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: MacosColors.systemGreenColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MacosIcon(
            CupertinoIcons.checkmark_circle_fill,
            color: MacosColors.systemGreenColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'Screenshot saved & copied to clipboard',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return MacosScaffold(
      toolBar: ToolBar(
        title: const Text('History'),
        titleWidth: 150,
        actions: [
          ToolBarIconButton(
            label: 'Refresh',
            icon: const MacosIcon(CupertinoIcons.refresh),
            showLabel: false,
            onPressed: () => context
                .read<ScreenshotBloc>()
                .add(const LoadScreenshotHistory()),
          ),
        ],
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return BlocBuilder<ScreenshotBloc, ScreenshotState>(
              builder: (context, state) {
                if (state.status == ScreenshotStatus.loading) {
                  return const Center(child: ProgressCircle());
                }

                if (state.history.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MacosIcon(
                          CupertinoIcons.photo_on_rectangle,
                          size: 48,
                          color: MacosColors.systemGrayColor.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No screenshots yet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white54 : Colors.black45,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your captures will appear here',
                          style: TextStyle(
                            fontSize: 13,
                            color: MacosColors.systemGrayColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: state.history.length,
                  itemBuilder: (context, index) {
                    final screenshot = state.history[index];
                    return _HistoryItem(
                      filePath: screenshot.filePath,
                      capturedAt: screenshot.capturedAt,
                      onOpen: () => Process.run('open', [screenshot.filePath]),
                      onDelete: () => context
                          .read<ScreenshotBloc>()
                          .add(DeleteScreenshotRequested(screenshot.filePath)),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _HistoryItem extends StatefulWidget {
  final String filePath;
  final DateTime capturedAt;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _HistoryItem({
    required this.filePath,
    required this.capturedAt,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  State<_HistoryItem> createState() => _HistoryItemState();
}

class _HistoryItemState extends State<_HistoryItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;
    final file = File(widget.filePath);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onOpen,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isHovered
                  ? MacosTheme.of(context).primaryColor
                  : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.08)),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Thumbnail
                file.existsSync()
                    ? Image.file(file, fit: BoxFit.cover)
                    : Container(
                        color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        child: const Center(
                          child: MacosIcon(
                            CupertinoIcons.photo,
                            color: MacosColors.systemGrayColor,
                          ),
                        ),
                      ),

                // Gradient overlay on hover
                if (_isHovered)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),

                // Actions on hover
                if (_isHovered)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatTime(widget.capturedAt),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        MacosIconButton(
                          icon: const MacosIcon(
                            CupertinoIcons.trash,
                            color: Colors.white70,
                            size: 14,
                          ),
                          onPressed: widget.onDelete,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${date.day}/${date.month}';
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return MacosScaffold(
      toolBar: const ToolBar(
        title: Text('Settings'),
        titleWidth: 150,
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                if (state.settings == null) {
                  return const Center(child: ProgressCircle());
                }

                final settings = state.settings!;

                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Save Location Section
                      _SettingsSection(
                        title: 'Save Location',
                        children: [
                          _SettingsRow(
                            label: 'Screenshots folder',
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    settings.savePath,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: MacosColors.systemGrayColor,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                PushButton(
                                  controlSize: ControlSize.small,
                                  secondary: true,
                                  onPressed: () => Process.run('open', [settings.savePath]),
                                  child: const Text('Open'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Behavior Section
                      _SettingsSection(
                        title: 'After Capture',
                        children: [
                          _SettingsRow(
                            label: 'Copy to clipboard',
                            child: MacosSwitch(
                              value: settings.copyToClipboard,
                              onChanged: (value) => context
                                  .read<SettingsBloc>()
                                  .add(ToggleCopyToClipboard(value)),
                            ),
                          ),
                          _SettingsRow(
                            label: 'Save to disk',
                            child: MacosSwitch(
                              value: settings.saveToFile,
                              onChanged: (value) => context
                                  .read<SettingsBloc>()
                                  .add(ToggleSaveToFile(value)),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Shortcuts Section
                      _SettingsSection(
                        title: 'Keyboard Shortcuts',
                        children: [
                          _ShortcutRow(label: 'Capture Full Screen', shortcut: '⌘⇧3'),
                          _ShortcutRow(label: 'Capture Selection', shortcut: '⌘⇧4'),
                          _ShortcutRow(label: 'Capture Window', shortcut: '⌘⇧5'),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.02),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06),
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _SettingsRow({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  final String label;
  final String shortcut;

  const _ShortcutRow({
    required this.label,
    required this.shortcut,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = MacosTheme.brightnessOf(context) == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              shortcut,
              style: TextStyle(
                fontSize: 12,
                fontFamily: '.SF NS Text',
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
