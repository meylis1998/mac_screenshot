import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/capture_settings.dart';
import '../repositories/settings_repository.dart';

class SaveSettings implements UseCase<Unit, SaveSettingsParams> {
  final SettingsRepository repository;

  SaveSettings(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SaveSettingsParams params) {
    return repository.saveSettings(params.settings);
  }
}

class SaveSettingsParams extends Equatable {
  final CaptureSettings settings;

  const SaveSettingsParams({required this.settings});

  @override
  List<Object?> get props => [settings];
}
