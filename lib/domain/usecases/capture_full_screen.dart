import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/screenshot.dart';
import '../repositories/screenshot_repository.dart';

class CaptureFullScreen implements UseCase<Screenshot, CaptureFullScreenParams> {
  final ScreenshotRepository repository;

  CaptureFullScreen(this.repository);

  @override
  Future<Either<Failure, Screenshot>> call(CaptureFullScreenParams params) {
    return repository.captureFullScreen(savePath: params.savePath);
  }
}

class CaptureFullScreenParams extends Equatable {
  final String savePath;

  const CaptureFullScreenParams({required this.savePath});

  @override
  List<Object?> get props => [savePath];
}
