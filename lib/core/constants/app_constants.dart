abstract class AppConstants {
  static const String appName = 'Mac Screenshot';
  static const String appVersion = '1.0.0';

  // Default save location
  static const String defaultSaveFolder = 'Screenshots';

  // Screenshot file naming
  static const String screenshotPrefix = 'Screenshot';
  static const String screenshotExtension = 'png';

  // Hotkey identifiers
  static const String hotkeyFullScreen = 'fullscreen_capture';
  static const String hotkeyRegion = 'region_capture';
  static const String hotkeyWindow = 'window_capture';
}

abstract class StorageKeys {
  static const String savePath = 'save_path';
  static const String copyToClipboard = 'copy_to_clipboard';
  static const String saveToFile = 'save_to_file';
  static const String hotkeyFullScreen = 'hotkey_fullscreen';
  static const String hotkeyRegion = 'hotkey_region';
  static const String hotkeyWindow = 'hotkey_window';
  static const String screenshotHistory = 'screenshot_history';
}
