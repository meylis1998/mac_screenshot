import 'package:equatable/equatable.dart';

import '../../../domain/entities/screenshot.dart';

enum ScreenshotStatus {
  initial,
  capturing,
  captured,
  copying,
  copied,
  loading,
  loaded,
  deleting,
  deleted,
  error,
}

class ScreenshotState extends Equatable {
  final ScreenshotStatus status;
  final Screenshot? lastScreenshot;
  final List<Screenshot> history;
  final String? errorMessage;

  const ScreenshotState({
    this.status = ScreenshotStatus.initial,
    this.lastScreenshot,
    this.history = const [],
    this.errorMessage,
  });

  ScreenshotState copyWith({
    ScreenshotStatus? status,
    Screenshot? lastScreenshot,
    List<Screenshot>? history,
    String? errorMessage,
  }) {
    return ScreenshotState(
      status: status ?? this.status,
      lastScreenshot: lastScreenshot ?? this.lastScreenshot,
      history: history ?? this.history,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, lastScreenshot, history, errorMessage];
}
