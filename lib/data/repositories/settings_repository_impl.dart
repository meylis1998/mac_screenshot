import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/capture_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../models/capture_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, CaptureSettings>> getSettings() async {
    try {
      final settings = await localDataSource.getSettings();
      return Right(settings);
    } catch (e) {
      return Left(StorageFailure('Failed to get settings: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveSettings(CaptureSettings settings) async {
    try {
      final settingsModel = CaptureSettingsModel.fromEntity(settings);
      await localDataSource.saveSettings(settingsModel);
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Failed to save settings: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> getDefaultSavePath() async {
    try {
      final path = await localDataSource.getDefaultSavePath();
      return Right(path);
    } catch (e) {
      return Left(StorageFailure('Failed to get default save path: $e'));
    }
  }
}
