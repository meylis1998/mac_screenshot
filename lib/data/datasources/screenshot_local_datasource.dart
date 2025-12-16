import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/entities/screenshot.dart';
import '../models/screenshot_model.dart';

abstract class ScreenshotLocalDataSource {
  Future<ScreenshotModel> captureFullScreen(String savePath);
  Future<ScreenshotModel> captureWindow(String savePath);
  Future<ScreenshotModel> captureRegion(String savePath);
  Future<void> copyToClipboard(Uint8List imageData);
  Future<Uint8List> getScreenshotData(String filePath);
  Future<List<ScreenshotModel>> getScreenshotHistory();
  Future<void> saveScreenshotToHistory(ScreenshotModel screenshot);
  Future<void> deleteScreenshot(String filePath);
}

class ScreenshotLocalDataSourceImpl implements ScreenshotLocalDataSource {
  final SharedPreferences sharedPreferences;
  final Uuid uuid;

  ScreenshotLocalDataSourceImpl({
    required this.sharedPreferences,
    required this.uuid,
  });

  @override
  Future<ScreenshotModel> captureFullScreen(String savePath) async {
    return _captureScreenshot(
      savePath: savePath,
      captureType: CaptureType.fullScreen,
      flags: ['-x'], // silent capture
    );
  }

  @override
  Future<ScreenshotModel> captureWindow(String savePath) async {
    return _captureScreenshot(
      savePath: savePath,
      captureType: CaptureType.window,
      flags: ['-wx'], // window selection, silent
    );
  }

  @override
  Future<ScreenshotModel> captureRegion(String savePath) async {
    return _captureScreenshot(
      savePath: savePath,
      captureType: CaptureType.region,
      flags: ['-ix'], // interactive region, silent
    );
  }

  Future<ScreenshotModel> _captureScreenshot({
    required String savePath,
    required CaptureType captureType,
    required List<String> flags,
  }) async {
    final id = uuid.v4();
    final timestamp = DateTime.now();
    final fileName =
        '${AppConstants.screenshotPrefix}_${timestamp.millisecondsSinceEpoch}.${AppConstants.screenshotExtension}';
    final filePath = '$savePath/$fileName';

    // Ensure directory exists
    final directory = Directory(savePath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    // Run screencapture command
    final result = await Process.run(
      'screencapture',
      [...flags, filePath],
    );

    if (result.exitCode != 0) {
      throw ScreenshotException(
        'Failed to capture screenshot: ${result.stderr}',
      );
    }

    // Check if file was created (user might cancel interactive modes)
    final file = File(filePath);
    if (!await file.exists()) {
      throw const ScreenshotException('Screenshot was cancelled');
    }

    // Get file info
    final stat = await file.stat();

    final screenshot = ScreenshotModel(
      id: id,
      filePath: filePath,
      captureType: captureType,
      capturedAt: timestamp,
      fileSize: stat.size,
    );

    // Save to history
    await saveScreenshotToHistory(screenshot);

    return screenshot;
  }

  @override
  Future<void> copyToClipboard(Uint8List imageData) async {
    final clipboard = SystemClipboard.instance;
    if (clipboard == null) {
      throw const ClipboardException('Clipboard not available');
    }

    final item = DataWriterItem();
    item.add(Formats.png(imageData));

    await clipboard.write([item]);
  }

  @override
  Future<Uint8List> getScreenshotData(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const StorageException('Screenshot file not found');
    }
    return file.readAsBytes();
  }

  @override
  Future<List<ScreenshotModel>> getScreenshotHistory() async {
    final historyJson = sharedPreferences.getString(StorageKeys.screenshotHistory);
    if (historyJson == null) {
      return [];
    }

    final List<dynamic> historyList = json.decode(historyJson);
    return historyList
        .map((item) => ScreenshotModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveScreenshotToHistory(ScreenshotModel screenshot) async {
    final history = await getScreenshotHistory();
    history.insert(0, screenshot);

    // Keep only last 50 screenshots in history
    final trimmedHistory = history.take(50).toList();

    final historyJson =
        json.encode(trimmedHistory.map((s) => s.toJson()).toList());
    await sharedPreferences.setString(StorageKeys.screenshotHistory, historyJson);
  }

  @override
  Future<void> deleteScreenshot(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    // Remove from history
    final history = await getScreenshotHistory();
    history.removeWhere((s) => s.filePath == filePath);

    final historyJson = json.encode(history.map((s) => s.toJson()).toList());
    await sharedPreferences.setString(StorageKeys.screenshotHistory, historyJson);
  }
}
