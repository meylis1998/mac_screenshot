import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ScreenshotFailure extends Failure {
  const ScreenshotFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class ClipboardFailure extends Failure {
  const ClipboardFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

class HotkeyFailure extends Failure {
  const HotkeyFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
