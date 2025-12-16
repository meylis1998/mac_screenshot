import 'package:equatable/equatable.dart';

enum CaptureType {
  fullScreen,
  window,
  region,
}

class Screenshot extends Equatable {
  final String id;
  final String filePath;
  final CaptureType captureType;
  final DateTime capturedAt;
  final int? width;
  final int? height;
  final int? fileSize;

  const Screenshot({
    required this.id,
    required this.filePath,
    required this.captureType,
    required this.capturedAt,
    this.width,
    this.height,
    this.fileSize,
  });

  @override
  List<Object?> get props => [
        id,
        filePath,
        captureType,
        capturedAt,
        width,
        height,
        fileSize,
      ];
}
