import 'package:equatable/equatable.dart';

abstract class ScreenshotEvent extends Equatable {
  const ScreenshotEvent();

  @override
  List<Object?> get props => [];
}

class CaptureFullScreenRequested extends ScreenshotEvent {
  const CaptureFullScreenRequested();
}

class CaptureWindowRequested extends ScreenshotEvent {
  const CaptureWindowRequested();
}

class CaptureRegionRequested extends ScreenshotEvent {
  const CaptureRegionRequested();
}

class CopyLastScreenshotToClipboard extends ScreenshotEvent {
  const CopyLastScreenshotToClipboard();
}

class LoadScreenshotHistory extends ScreenshotEvent {
  const LoadScreenshotHistory();
}

class DeleteScreenshotRequested extends ScreenshotEvent {
  final String filePath;

  const DeleteScreenshotRequested(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class ClearScreenshotState extends ScreenshotEvent {
  const ClearScreenshotState();
}
