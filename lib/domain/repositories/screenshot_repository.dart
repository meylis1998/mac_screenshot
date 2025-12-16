import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/screenshot.dart';

abstract class ScreenshotRepository {
  Future<Either<Failure, Screenshot>> captureFullScreen({
    required String savePath,
  });

  Future<Either<Failure, Screenshot>> captureWindow({
    required String savePath,
  });

  Future<Either<Failure, Screenshot>> captureRegion({
    required String savePath,
  });

  Future<Either<Failure, Unit>> copyToClipboard(Uint8List imageData);

  Future<Either<Failure, Uint8List>> getScreenshotData(String filePath);

  Future<Either<Failure, List<Screenshot>>> getScreenshotHistory();

  Future<Either<Failure, Unit>> deleteScreenshot(String filePath);
}
