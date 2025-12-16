import 'package:equatable/equatable.dart';

class CaptureSettings extends Equatable {
  final String savePath;
  final bool copyToClipboard;
  final bool saveToFile;
  final String? hotkeyFullScreen;
  final String? hotkeyRegion;
  final String? hotkeyWindow;

  const CaptureSettings({
    required this.savePath,
    this.copyToClipboard = true,
    this.saveToFile = true,
    this.hotkeyFullScreen,
    this.hotkeyRegion,
    this.hotkeyWindow,
  });

  CaptureSettings copyWith({
    String? savePath,
    bool? copyToClipboard,
    bool? saveToFile,
    String? hotkeyFullScreen,
    String? hotkeyRegion,
    String? hotkeyWindow,
  }) {
    return CaptureSettings(
      savePath: savePath ?? this.savePath,
      copyToClipboard: copyToClipboard ?? this.copyToClipboard,
      saveToFile: saveToFile ?? this.saveToFile,
      hotkeyFullScreen: hotkeyFullScreen ?? this.hotkeyFullScreen,
      hotkeyRegion: hotkeyRegion ?? this.hotkeyRegion,
      hotkeyWindow: hotkeyWindow ?? this.hotkeyWindow,
    );
  }

  @override
  List<Object?> get props => [
        savePath,
        copyToClipboard,
        saveToFile,
        hotkeyFullScreen,
        hotkeyRegion,
        hotkeyWindow,
      ];
}
