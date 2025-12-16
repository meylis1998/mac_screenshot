import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../repositories/screenshot_repository.dart';

class CopyToClipboard implements UseCase<Unit, CopyToClipboardParams> {
  final ScreenshotRepository repository;

  CopyToClipboard(this.repository);

  @override
  Future<Either<Failure, Unit>> call(CopyToClipboardParams params) {
    return repository.copyToClipboard(params.imageData);
  }
}

class CopyToClipboardParams extends Equatable {
  final Uint8List imageData;

  const CopyToClipboardParams({required this.imageData});

  @override
  List<Object?> get props => [imageData];
}
