import 'package:flutter/services.dart';

class PermissionService {
  static const _channel = MethodChannel('com.screenshot.app/permissions');

  /// Requests screen capture permission from the user.
  /// Returns true if permission is granted, false otherwise.
  /// This will show the system permission dialog if not already granted.
  static Future<bool> requestScreenCapturePermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestScreenCapturePermission');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to request screen capture permission: ${e.message}');
      return false;
    }
  }

  /// Checks if screen capture permission is granted without prompting.
  /// Returns true if permission is granted, false otherwise.
  static Future<bool> checkScreenCapturePermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('checkScreenCapturePermission');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Failed to check screen capture permission: ${e.message}');
      return false;
    }
  }
}
