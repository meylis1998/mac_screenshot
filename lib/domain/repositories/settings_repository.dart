import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/capture_settings.dart';

abstract class SettingsRepository {
  Future<Either<Failure, CaptureSettings>> getSettings();

  Future<Either<Failure, Unit>> saveSettings(CaptureSettings settings);

  Future<Either<Failure, String>> getDefaultSavePath();
}
