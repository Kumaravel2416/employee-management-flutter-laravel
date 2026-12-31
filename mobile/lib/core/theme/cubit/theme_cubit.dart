// Light/dark theme switching (SPEC.md FR-10, §13.8).
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_state.dart';

/// ViewModel for the light/dark toggle in the app bar.
///
/// Exposed via `injection.dart` and provided above `MaterialApp` in
/// `main.dart`; toggled from `EmployeeListScreen`'s app bar button.
/// Unit tested in `test/core/theme/cubit/theme_cubit_test.dart`.
class ThemeCubit extends Cubit<ThemeState> {
  /// Creates the cubit in the platform-following mode.
  ThemeCubit() : super(const ThemeState());

  /// Flips between dark and light.
  ///
  /// From [ThemeMode.system] the first tap goes to dark (the user asked for a
  /// change, so following the OS is no longer "their choice"); afterwards the
  /// toggle alternates light/dark (SPEC.md §13.8).
  void toggleTheme() {
    final isDark = state.themeMode == ThemeMode.dark;

    emit(ThemeState(themeMode: isDark ? ThemeMode.light : ThemeMode.dark));
  }
}
