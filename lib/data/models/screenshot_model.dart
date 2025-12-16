import '../../domain/entities/screenshot.dart';

class ScreenshotModel extends Screenshot {
  const ScreenshotModel({
    required super.id,
    required super.filePath,
    required super.captureType,
    required super.capturedAt,
    super.width,
    super.height,
    super.fileSize,
  });

  factory ScreenshotModel.fromJson(Map<String, dynamic> json) {
    return ScreenshotModel(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      captureType: CaptureType.values.firstWhere(
        (e) => e.name == json['captureType'],
        orElse: () => CaptureType.fullScreen,
      ),
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      width: json['width'] as int?,
      height: json['height'] as int?,
      fileSize: json['fileSize'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'captureType': captureType.name,
      'capturedAt': capturedAt.toIso8601String(),
      'width': width,
      'height': height,
      'fileSize': fileSize,
    };
  }

  factory ScreenshotModel.fromEntity(Screenshot screenshot) {
    return ScreenshotModel(
      id: screenshot.id,
      filePath: screenshot.filePath,
      captureType: screenshot.captureType,
      capturedAt: screenshot.capturedAt,
      width: screenshot.width,
      height: screenshot.height,
      fileSize: screenshot.fileSize,
    );
  }
}
