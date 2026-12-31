// The app's type scale, built on the bundled Inter font family.
//
// The Inter .ttf files ship as assets (pubspec.yaml), so typography works
// fully offline and widget tests never hit the network; main.dart disables
// google_fonts runtime fetching for the same reason.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Seed colour for both Material 3 schemes: a professional indigo.
const Color seedColor = Color(0xFF4F46E5);

/// Builds the Inter text theme for a given base [TextTheme].
///
/// Input: the platform base theme (usually `ThemeData.typography` black or
/// white). Output: the same structure with Inter applied to every style and
/// letter-spacing tightened on titles for a premium look.
TextTheme buildAppTextTheme(TextTheme base) {
  final interTheme = GoogleFonts.interTextTheme(base);

  return interTheme
      .copyWith(
        headlineSmall: interTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        titleLarge: interTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: interTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: interTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      )
      .apply(displayColor: base.displayLarge?.color, bodyColor: base.bodyLarge?.color);
}
