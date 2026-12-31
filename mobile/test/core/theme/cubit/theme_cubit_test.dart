import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/theme/cubit/theme_cubit.dart';
import 'package:employee_management/core/theme/cubit/theme_state.dart';

void main() {
  group('ThemeCubit', () {
    test('starts following the platform theme mode', () {
      final cubit = ThemeCubit();

      expect(cubit.state.themeMode, ThemeMode.system);
    });

    test('first toggle switches to dark from system', () {
      final cubit = ThemeCubit();

      cubit.toggleTheme();

      expect(cubit.state.themeMode, ThemeMode.dark);
    });

    test('toggle alternates between dark and light', () {
      final cubit = ThemeCubit()..toggleTheme();

      expect(cubit.state.themeMode, ThemeMode.dark);

      cubit.toggleTheme();

      expect(cubit.state.themeMode, ThemeMode.light);

      cubit.toggleTheme();

      expect(cubit.state.themeMode, ThemeMode.dark);
    });

    test('emits a distinct state on every toggle', () async {
      final cubit = ThemeCubit();
      final states = <ThemeState>[];
      final subscription = cubit.stream.listen(states.add);

      cubit.toggleTheme();
      cubit.toggleTheme();

      // bloc's broadcast stream delivers asynchronously; flush the queue.
      await Future<void>.delayed(Duration.zero);

      expect(states.map((state) => state.themeMode), [ThemeMode.dark, ThemeMode.light]);

      await subscription.cancel();
      await cubit.close();
    });
  });
}
