import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/screenshot.dart';
import '../repositories/screenshot_repository.dart';

class CaptureWindow implements UseCase<Screenshot, CaptureWindowParams> {
  final ScreenshotRepository repository;

  CaptureWindow(this.repository);

  @override
  Future<Either<Failure, Screenshot>> call(CaptureWindowParams params) {
    return repository.captureWindow(savePath: params.savePath);
  }
}

class CaptureWindowParams extends Equatable {
  final String savePath;

  const CaptureWindowParams({required this.savePath});

  @override
  List<Object?> get props => [savePath];
}
