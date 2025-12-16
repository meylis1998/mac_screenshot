import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecases/usecase.dart';
import '../../../domain/entities/capture_settings.dart';
import '../../../domain/usecases/capture_full_screen.dart';
import '../../../domain/usecases/capture_region.dart';
import '../../../domain/usecases/capture_window.dart';
import '../../../domain/usecases/copy_to_clipboard.dart';
import '../../../domain/usecases/get_screenshot_history.dart';
import '../../../domain/repositories/screenshot_repository.dart';
import '../../../domain/repositories/settings_repository.dart';
import 'screenshot_event.dart';
import 'screenshot_state.dart';

class ScreenshotBloc extends Bloc<ScreenshotEvent, ScreenshotState> {
  final CaptureFullScreen captureFullScreen;
  final CaptureWindow captureWindow;
  final CaptureRegion captureRegion;
  final CopyToClipboard copyToClipboard;
  final GetScreenshotHistory getScreenshotHistory;
  final ScreenshotRepository screenshotRepository;
  final SettingsRepository settingsRepository;

  CaptureSettings? _currentSettings;

  ScreenshotBloc({
    required this.captureFullScreen,
    required this.captureWindow,
    required this.captureRegion,
    required this.copyToClipboard,
    required this.getScreenshotHistory,
    required this.screenshotRepository,
    required this.settingsRepository,
  }) : super(const ScreenshotState()) {
    on<CaptureFullScreenRequested>(_onCaptureFullScreen);
    on<CaptureWindowRequested>(_onCaptureWindow);
    on<CaptureRegionRequested>(_onCaptureRegion);
    on<CopyLastScreenshotToClipboard>(_onCopyToClipboard);
    on<LoadScreenshotHistory>(_onLoadHistory);
    on<DeleteScreenshotRequested>(_onDeleteScreenshot);
    on<ClearScreenshotState>(_onClearState);
  }

  Future<CaptureSettings> _getSettings() async {
    if (_currentSettings != null) return _currentSettings!;

    final result = await settingsRepository.getSettings();
    return result.fold(
      (failure) async {
        final pathResult = await settingsRepository.getDefaultSavePath();
        return pathResult.fold(
          (_) => const CaptureSettings(savePath: ''),
          (path) => CaptureSettings(savePath: path),
        );
      },
      (settings) {
        _currentSettings = settings;
        return settings;
      },
    );
  }

  Future<void> _onCaptureFullScreen(
    CaptureFullScreenRequested event,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.capturing));

    final settings = await _getSettings();
    final result = await captureFullScreen(
      CaptureFullScreenParams(savePath: settings.savePath),
    );

    await result.fold(
      (failure) async {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (screenshot) async {
        // Add to history immediately
        final updatedHistory = [screenshot, ...state.history];
        emit(state.copyWith(
          status: ScreenshotStatus.captured,
          lastScreenshot: screenshot,
          history: updatedHistory,
        ));

        // Copy to clipboard if enabled
        if (settings.copyToClipboard) {
          await _copyScreenshotToClipboard(screenshot.filePath, emit);
        }
      },
    );
  }

  Future<void> _onCaptureWindow(
    CaptureWindowRequested event,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.capturing));

    final settings = await _getSettings();
    final result = await captureWindow(
      CaptureWindowParams(savePath: settings.savePath),
    );

    await result.fold(
      (failure) async {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (screenshot) async {
        // Add to history immediately
        final updatedHistory = [screenshot, ...state.history];
        emit(state.copyWith(
          status: ScreenshotStatus.captured,
          lastScreenshot: screenshot,
          history: updatedHistory,
        ));

        if (settings.copyToClipboard) {
          await _copyScreenshotToClipboard(screenshot.filePath, emit);
        }
      },
    );
  }

  Future<void> _onCaptureRegion(
    CaptureRegionRequested event,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.capturing));

    final settings = await _getSettings();
    final result = await captureRegion(
      CaptureRegionParams(savePath: settings.savePath),
    );

    await result.fold(
      (failure) async {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (screenshot) async {
        // Add to history immediately
        final updatedHistory = [screenshot, ...state.history];
        emit(state.copyWith(
          status: ScreenshotStatus.captured,
          lastScreenshot: screenshot,
          history: updatedHistory,
        ));

        if (settings.copyToClipboard) {
          await _copyScreenshotToClipboard(screenshot.filePath, emit);
        }
      },
    );
  }

  Future<void> _copyScreenshotToClipboard(
    String filePath,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.copying));

    final dataResult = await screenshotRepository.getScreenshotData(filePath);
    await dataResult.fold(
      (failure) async {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (imageData) async {
        final copyResult =
            await copyToClipboard(CopyToClipboardParams(imageData: imageData));
        copyResult.fold(
          (failure) {
            emit(state.copyWith(
              status: ScreenshotStatus.error,
              errorMessage: failure.message,
            ));
          },
          (_) {
            emit(state.copyWith(status: ScreenshotStatus.copied));
          },
        );
      },
    );
  }

  Future<void> _onCopyToClipboard(
    CopyLastScreenshotToClipboard event,
    Emitter<ScreenshotState> emit,
  ) async {
    if (state.lastScreenshot == null) return;

    await _copyScreenshotToClipboard(state.lastScreenshot!.filePath, emit);
  }

  Future<void> _onLoadHistory(
    LoadScreenshotHistory event,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.loading));

    final result = await getScreenshotHistory(const NoParams());

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (history) {
        emit(state.copyWith(
          status: ScreenshotStatus.loaded,
          history: history,
        ));
      },
    );
  }

  Future<void> _onDeleteScreenshot(
    DeleteScreenshotRequested event,
    Emitter<ScreenshotState> emit,
  ) async {
    emit(state.copyWith(status: ScreenshotStatus.deleting));

    final result = await screenshotRepository.deleteScreenshot(event.filePath);

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: ScreenshotStatus.error,
          errorMessage: failure.message,
        ));
      },
      (_) {
        final updatedHistory =
            state.history.where((s) => s.filePath != event.filePath).toList();
        emit(state.copyWith(
          status: ScreenshotStatus.deleted,
          history: updatedHistory,
        ));
      },
    );
  }

  void _onClearState(
    ClearScreenshotState event,
    Emitter<ScreenshotState> emit,
  ) {
    emit(state.copyWith(status: ScreenshotStatus.initial));
  }

  void updateSettings(CaptureSettings settings) {
    _currentSettings = settings;
  }
}
