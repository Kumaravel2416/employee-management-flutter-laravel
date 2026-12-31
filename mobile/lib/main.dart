import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/cubit/theme_state.dart';
import 'features/employees/views/employee_list_screen.dart';
import 'injection.dart';

/// Application entry point.
///
/// Boot order matters: fonts are pinned to the bundled assets first (no HTTP
/// font fetching, ever - offline-safe and deterministic in tests), then the
/// container is wired, then the widget tree runs.
Future<void> main() async {
  // Inter ships as an asset (pubspec.yaml); refusing runtime fetching means
  // the UI cannot silently depend on the network at first paint.
  GoogleFonts.config.allowRuntimeFetching = false;

  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies();

  runApp(const EmployeeManagementApp());
}

/// Root widget: theme plumbing plus the single screen.
///
/// [ThemeCubit] is provided here (above [MaterialApp]) so the app bar toggle
/// works from any depth and the mode survives screen transitions.
class EmployeeManagementApp extends StatelessWidget {
  /// Creates the root widget.
  const EmployeeManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Employee Management',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: themeState.themeMode,
            home: const EmployeeListScreen(),
          );
        },
      ),
    );
  }
}
