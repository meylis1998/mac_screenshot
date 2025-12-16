import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecases/usecase.dart';
import '../../../domain/usecases/get_settings.dart';
import '../../../domain/usecases/save_settings.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettings getSettings;
  final SaveSettings saveSettings;

  SettingsBloc({
    required this.getSettings,
    required this.saveSettings,
  }) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateSettings>(_onUpdateSettings);
    on<ChangeSavePath>(_onChangeSavePath);
    on<ToggleCopyToClipboard>(_onToggleCopyToClipboard);
    on<ToggleSaveToFile>(_onToggleSaveToFile);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading));

    final result = await getSettings(const NoParams());

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: SettingsStatus.error,
          errorMessage: failure.message,
        ));
      },
      (settings) {
        emit(state.copyWith(
          status: SettingsStatus.loaded,
          settings: settings,
        ));
      },
    );
  }

  Future<void> _onUpdateSettings(
    UpdateSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.saving));

    final result = await saveSettings(SaveSettingsParams(settings: event.settings));

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: SettingsStatus.error,
          errorMessage: failure.message,
        ));
      },
      (_) {
        emit(state.copyWith(
          status: SettingsStatus.saved,
          settings: event.settings,
        ));
      },
    );
  }

  Future<void> _onChangeSavePath(
    ChangeSavePath event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(savePath: event.path);
    add(UpdateSettings(updatedSettings));
  }

  Future<void> _onToggleCopyToClipboard(
    ToggleCopyToClipboard event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings =
        state.settings!.copyWith(copyToClipboard: event.enabled);
    add(UpdateSettings(updatedSettings));
  }

  Future<void> _onToggleSaveToFile(
    ToggleSaveToFile event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.settings == null) return;

    final updatedSettings = state.settings!.copyWith(saveToFile: event.enabled);
    add(UpdateSettings(updatedSettings));
  }
}
