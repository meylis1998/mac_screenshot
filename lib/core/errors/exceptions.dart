class ScreenshotException implements Exception {
  final String message;

  const ScreenshotException(this.message);

  @override
  String toString() => 'ScreenshotException: $message';
}

class StorageException implements Exception {
  final String message;

  const StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}

class ClipboardException implements Exception {
  final String message;

  const ClipboardException(this.message);

  @override
  String toString() => 'ClipboardException: $message';
}

class PermissionException implements Exception {
  final String message;

  const PermissionException(this.message);

  @override
  String toString() => 'PermissionException: $message';
}
