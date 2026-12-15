import 'package:material_ui/material_ui.dart';

/// 4 pt grid. Screen padding 20.
abstract final class WmSpace {
  static const xxs = 4.0, xs = 8.0, sm = 12.0, md = 16.0, lg = 24.0, xl = 32.0;
  static const screen = 20.0;
}

/// Inputs 8, cards 12, buttons and chips are pills.
abstract final class WmRadius {
  static const input = BorderRadius.all(Radius.circular(8));
  static const card = BorderRadius.all(Radius.circular(12));
  static const pill = BorderRadius.all(Radius.circular(999));
}

abstract final class WmSize {
  static const touch = 48.0;
  static const button = 52.0;
  static const icon = 24.0;
}

/// 200 ms ease-out; zero when the system asks for reduced motion.
abstract final class WmMotion {
  static const curve = Curves.easeOut;
  static bool reduced(BuildContext c) =>
      MediaQuery.maybeDisableAnimationsOf(c) ?? false;
  static Duration of(BuildContext c) =>
      reduced(c) ? Duration.zero : const Duration(milliseconds: 200);
}
