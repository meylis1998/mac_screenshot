import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

import '../core/constants/app_constants.dart';

enum HotkeyAction {
  captureFullScreen,
  captureWindow,
  captureRegion,
}

typedef HotkeyCallback = void Function(HotkeyAction action);

class HotkeyService {
  HotkeyCallback? _callback;

  HotKey? _fullScreenHotkey;
  HotKey? _windowHotkey;
  HotKey? _regionHotkey;

  void setCallback(HotkeyCallback callback) {
    _callback = callback;
  }

  Future<void> registerDefaultHotkeys() async {
    await _registerFullScreenHotkey();
    await _registerWindowHotkey();
    await _registerRegionHotkey();
  }

  Future<void> _registerFullScreenHotkey() async {
    // Cmd+Shift+3 for full screen
    _fullScreenHotkey = HotKey(
      key: PhysicalKeyboardKey.digit3,
      modifiers: [HotKeyModifier.meta, HotKeyModifier.shift],
      identifier: AppConstants.hotkeyFullScreen,
      scope: HotKeyScope.system,
    );

    await hotKeyManager.register(
      _fullScreenHotkey!,
      keyDownHandler: (_) {
        _callback?.call(HotkeyAction.captureFullScreen);
      },
    );
  }

  Future<void> _registerWindowHotkey() async {
    // Cmd+Shift+5 for window
    _windowHotkey = HotKey(
      key: PhysicalKeyboardKey.digit5,
      modifiers: [HotKeyModifier.meta, HotKeyModifier.shift],
      identifier: AppConstants.hotkeyWindow,
      scope: HotKeyScope.system,
    );

    await hotKeyManager.register(
      _windowHotkey!,
      keyDownHandler: (_) {
        _callback?.call(HotkeyAction.captureWindow);
      },
    );
  }

  Future<void> _registerRegionHotkey() async {
    // Cmd+Shift+4 for region
    _regionHotkey = HotKey(
      key: PhysicalKeyboardKey.digit4,
      modifiers: [HotKeyModifier.meta, HotKeyModifier.shift],
      identifier: AppConstants.hotkeyRegion,
      scope: HotKeyScope.system,
    );

    await hotKeyManager.register(
      _regionHotkey!,
      keyDownHandler: (_) {
        _callback?.call(HotkeyAction.captureRegion);
      },
    );
  }

  Future<void> unregisterAllHotkeys() async {
    if (_fullScreenHotkey != null) {
      await hotKeyManager.unregister(_fullScreenHotkey!);
    }
    if (_windowHotkey != null) {
      await hotKeyManager.unregister(_windowHotkey!);
    }
    if (_regionHotkey != null) {
      await hotKeyManager.unregister(_regionHotkey!);
    }
  }

  String getFullScreenHotkeyDisplay() => 'Cmd+Shift+3';
  String getWindowHotkeyDisplay() => 'Cmd+Shift+5';
  String getRegionHotkeyDisplay() => 'Cmd+Shift+4';

  void dispose() {
    unregisterAllHotkeys();
  }
}
