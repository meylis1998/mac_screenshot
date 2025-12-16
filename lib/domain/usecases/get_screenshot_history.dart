import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/screenshot.dart';
import '../repositories/screenshot_repository.dart';

class GetScreenshotHistory implements UseCase<List<Screenshot>, NoParams> {
  final ScreenshotRepository repository;

  GetScreenshotHistory(this.repository);

  @override
  Future<Either<Failure, List<Screenshot>>> call(NoParams params) {
    return repository.getScreenshotHistory();
  }
}
