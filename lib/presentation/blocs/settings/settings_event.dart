import 'package:equatable/equatable.dart';

import '../../../domain/entities/capture_settings.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

class UpdateSettings extends SettingsEvent {
  final CaptureSettings settings;

  const UpdateSettings(this.settings);

  @override
  List<Object?> get props => [settings];
}

class ChangeSavePath extends SettingsEvent {
  final String path;

  const ChangeSavePath(this.path);

  @override
  List<Object?> get props => [path];
}

class ToggleCopyToClipboard extends SettingsEvent {
  final bool enabled;

  const ToggleCopyToClipboard(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class ToggleSaveToFile extends SettingsEvent {
  final bool enabled;

  const ToggleSaveToFile(this.enabled);

  @override
  List<Object?> get props => [enabled];
}
