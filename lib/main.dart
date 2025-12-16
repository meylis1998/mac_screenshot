import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';

import 'core/theme/app_theme.dart';
import 'injection_container.dart' as di;
import 'presentation/blocs/screenshot/screenshot_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'services/permission_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();

  // Request screen capture permission at startup
  await PermissionService.requestScreenCapturePermission();

  runApp(const MacScreenshotApp());
}

class MacScreenshotApp extends StatelessWidget {
  const MacScreenshotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ScreenshotBloc>(
          create: (_) => di.sl<ScreenshotBloc>(),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => di.sl<SettingsBloc>(),
        ),
      ],
      child: MacosApp(
        title: 'Mac Screenshot',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        home: const HomePage(),
      ),
    );
  }
}
