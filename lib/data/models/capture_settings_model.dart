import '../../domain/entities/capture_settings.dart';

class CaptureSettingsModel extends CaptureSettings {
  const CaptureSettingsModel({
    required super.savePath,
    super.copyToClipboard,
    super.saveToFile,
    super.hotkeyFullScreen,
    super.hotkeyRegion,
    super.hotkeyWindow,
  });

  factory CaptureSettingsModel.fromJson(Map<String, dynamic> json) {
    return CaptureSettingsModel(
      savePath: json['savePath'] as String,
      copyToClipboard: json['copyToClipboard'] as bool? ?? true,
      saveToFile: json['saveToFile'] as bool? ?? true,
      hotkeyFullScreen: json['hotkeyFullScreen'] as String?,
      hotkeyRegion: json['hotkeyRegion'] as String?,
      hotkeyWindow: json['hotkeyWindow'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'savePath': savePath,
      'copyToClipboard': copyToClipboard,
      'saveToFile': saveToFile,
      'hotkeyFullScreen': hotkeyFullScreen,
      'hotkeyRegion': hotkeyRegion,
      'hotkeyWindow': hotkeyWindow,
    };
  }

  factory CaptureSettingsModel.fromEntity(CaptureSettings settings) {
    return CaptureSettingsModel(
      savePath: settings.savePath,
      copyToClipboard: settings.copyToClipboard,
      saveToFile: settings.saveToFile,
      hotkeyFullScreen: settings.hotkeyFullScreen,
      hotkeyRegion: settings.hotkeyRegion,
      hotkeyWindow: settings.hotkeyWindow,
    );
  }
}
