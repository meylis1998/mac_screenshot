import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/capture_settings_model.dart';

abstract class SettingsLocalDataSource {
  Future<CaptureSettingsModel> getSettings();
  Future<void> saveSettings(CaptureSettingsModel settings);
  Future<String> getDefaultSavePath();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;

  SettingsLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<CaptureSettingsModel> getSettings() async {
    final savePath = sharedPreferences.getString(StorageKeys.savePath) ??
        await getDefaultSavePath();
    final copyToClipboard =
        sharedPreferences.getBool(StorageKeys.copyToClipboard) ?? true;
    final saveToFile =
        sharedPreferences.getBool(StorageKeys.saveToFile) ?? true;
    final hotkeyFullScreen =
        sharedPreferences.getString(StorageKeys.hotkeyFullScreen);
    final hotkeyRegion =
        sharedPreferences.getString(StorageKeys.hotkeyRegion);
    final hotkeyWindow =
        sharedPreferences.getString(StorageKeys.hotkeyWindow);

    return CaptureSettingsModel(
      savePath: savePath,
      copyToClipboard: copyToClipboard,
      saveToFile: saveToFile,
      hotkeyFullScreen: hotkeyFullScreen,
      hotkeyRegion: hotkeyRegion,
      hotkeyWindow: hotkeyWindow,
    );
  }

  @override
  Future<void> saveSettings(CaptureSettingsModel settings) async {
    await sharedPreferences.setString(StorageKeys.savePath, settings.savePath);
    await sharedPreferences.setBool(
      StorageKeys.copyToClipboard,
      settings.copyToClipboard,
    );
    await sharedPreferences.setBool(StorageKeys.saveToFile, settings.saveToFile);

    if (settings.hotkeyFullScreen != null) {
      await sharedPreferences.setString(
        StorageKeys.hotkeyFullScreen,
        settings.hotkeyFullScreen!,
      );
    }
    if (settings.hotkeyRegion != null) {
      await sharedPreferences.setString(
        StorageKeys.hotkeyRegion,
        settings.hotkeyRegion!,
      );
    }
    if (settings.hotkeyWindow != null) {
      await sharedPreferences.setString(
        StorageKeys.hotkeyWindow,
        settings.hotkeyWindow!,
      );
    }
  }

  @override
  Future<String> getDefaultSavePath() async {
    // Get user's Pictures directory
    final homeDir = Platform.environment['HOME'];
    if (homeDir != null) {
      final picturesPath =
          '$homeDir/Pictures/${AppConstants.defaultSaveFolder}';
      final directory = Directory(picturesPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return picturesPath;
    }

    // Fallback to app documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final screenshotsPath = '${appDir.path}/${AppConstants.defaultSaveFolder}';
    final directory = Directory(screenshotsPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return screenshotsPath;
  }
}
