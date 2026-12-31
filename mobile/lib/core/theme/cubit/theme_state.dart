// Light/dark theme state for the whole app (SPEC.md FR-10, §13.8).
//
// The app starts in [ThemeMode.system]; the first toggle switches to dark and
// further taps alternate light/dark. Not persisted: the assessment keeps the
// dependency list minimal (no shared_preferences), and the choice resets on
// relaunch by design.
library;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Immutable theme state: the mode applied to `MaterialApp.themeMode`.
final class ThemeState extends Equatable {
  /// Creates the state with a theme mode (defaults to following the OS).
  const ThemeState({this.themeMode = ThemeMode.system});

  /// Mode currently applied by the app.
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}
