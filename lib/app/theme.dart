import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Material theme built from the tokens, so framework pieces (bottom nav,
/// sheets, switches, refresh) match the custom components.
ThemeData buildTheme(WmColors c, Brightness b) => ThemeData(
  brightness: b,
  colorScheme: ColorScheme.fromSeed(seedColor: c.primary, brightness: b)
      .copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        surface: c.surface,
        onSurface: c.textPrimary,
        error: c.error,
      ),
  scaffoldBackgroundColor: c.background,
  fontFamily: 'packages/wm_ui/Poppins',
  splashFactory: NoSplash.splashFactory,
);
