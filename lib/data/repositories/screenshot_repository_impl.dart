import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/screenshot.dart';
import '../../domain/repositories/screenshot_repository.dart';
import '../datasources/screenshot_local_datasource.dart';

class ScreenshotRepositoryImpl implements ScreenshotRepository {
  final ScreenshotLocalDataSource localDataSource;

  ScreenshotRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, Screenshot>> captureFullScreen({
    required String savePath,
  }) async {
    try {
      final screenshot = await localDataSource.captureFullScreen(savePath);
      return Right(screenshot);
    } on ScreenshotException catch (e) {
      return Left(ScreenshotFailure(e.message));
    } catch (e) {
      return Left(ScreenshotFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Screenshot>> captureWindow({
    required String savePath,
  }) async {
    try {
      final screenshot = await localDataSource.captureWindow(savePath);
      return Right(screenshot);
    } on ScreenshotException catch (e) {
      return Left(ScreenshotFailure(e.message));
    } catch (e) {
      return Left(ScreenshotFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Screenshot>> captureRegion({
    required String savePath,
  }) async {
    try {
      final screenshot = await localDataSource.captureRegion(savePath);
      return Right(screenshot);
    } on ScreenshotException catch (e) {
      return Left(ScreenshotFailure(e.message));
    } catch (e) {
      return Left(ScreenshotFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> copyToClipboard(Uint8List imageData) async {
    try {
      await localDataSource.copyToClipboard(imageData);
      return const Right(unit);
    } on ClipboardException catch (e) {
      return Left(ClipboardFailure(e.message));
    } catch (e) {
      return Left(ClipboardFailure('Failed to copy to clipboard: $e'));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> getScreenshotData(String filePath) async {
    try {
      final data = await localDataSource.getScreenshotData(filePath);
      return Right(data);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(StorageFailure('Failed to read screenshot: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Screenshot>>> getScreenshotHistory() async {
    try {
      final history = await localDataSource.getScreenshotHistory();
      return Right(history);
    } catch (e) {
      return Left(StorageFailure('Failed to get screenshot history: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteScreenshot(String filePath) async {
    try {
      await localDataSource.deleteScreenshot(filePath);
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Failed to delete screenshot: $e'));
    }
  }
}
