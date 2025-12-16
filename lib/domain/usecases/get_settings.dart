import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/capture_settings.dart';
import '../repositories/settings_repository.dart';

class GetSettings implements UseCase<CaptureSettings, NoParams> {
  final SettingsRepository repository;

  GetSettings(this.repository);

  @override
  Future<Either<Failure, CaptureSettings>> call(NoParams params) {
    return repository.getSettings();
  }
}
