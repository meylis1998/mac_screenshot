import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'data/datasources/screenshot_local_datasource.dart';
import 'data/datasources/settings_local_datasource.dart';
import 'data/repositories/screenshot_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/repositories/screenshot_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/capture_full_screen.dart';
import 'domain/usecases/capture_region.dart';
import 'domain/usecases/capture_window.dart';
import 'domain/usecases/copy_to_clipboard.dart';
import 'domain/usecases/get_screenshot_history.dart';
import 'domain/usecases/get_settings.dart';
import 'domain/usecases/save_settings.dart';
import 'presentation/blocs/screenshot/screenshot_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'services/hotkey_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => const Uuid());

  // Services
  sl.registerLazySingleton(() => HotkeyService());

  // Data sources
  sl.registerLazySingleton<ScreenshotLocalDataSource>(
    () => ScreenshotLocalDataSourceImpl(
      sharedPreferences: sl(),
      uuid: sl(),
    ),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Repositories
  sl.registerLazySingleton<ScreenshotRepository>(
    () => ScreenshotRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(localDataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => CaptureFullScreen(sl()));
  sl.registerLazySingleton(() => CaptureWindow(sl()));
  sl.registerLazySingleton(() => CaptureRegion(sl()));
  sl.registerLazySingleton(() => CopyToClipboard(sl()));
  sl.registerLazySingleton(() => GetScreenshotHistory(sl()));
  sl.registerLazySingleton(() => GetSettings(sl()));
  sl.registerLazySingleton(() => SaveSettings(sl()));

  // BLoCs
  sl.registerFactory(
    () => ScreenshotBloc(
      captureFullScreen: sl(),
      captureWindow: sl(),
      captureRegion: sl(),
      copyToClipboard: sl(),
      getScreenshotHistory: sl(),
      screenshotRepository: sl(),
      settingsRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => SettingsBloc(
      getSettings: sl(),
      saveSettings: sl(),
    ),
  );
}
