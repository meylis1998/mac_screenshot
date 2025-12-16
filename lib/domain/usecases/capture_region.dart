import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/screenshot.dart';
import '../repositories/screenshot_repository.dart';

class CaptureRegion implements UseCase<Screenshot, CaptureRegionParams> {
  final ScreenshotRepository repository;

  CaptureRegion(this.repository);

  @override
  Future<Either<Failure, Screenshot>> call(CaptureRegionParams params) {
    return repository.captureRegion(savePath: params.savePath);
  }
}

class CaptureRegionParams extends Equatable {
  final String savePath;

  const CaptureRegionParams({required this.savePath});

  @override
  List<Object?> get props => [savePath];
}
