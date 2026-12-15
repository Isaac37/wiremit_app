import 'package:material_ui/material_ui.dart';

/// The brief's type scale. height = line height / size, so it scales.
class WmText {
  const WmText(this.primary, this.secondary);

  final Color primary, secondary;

  static const tabular = [FontFeature.tabularFigures()];

  TextStyle _s(double size, double line, FontWeight w, Color c) => TextStyle(
    fontFamily: 'Poppins',
    package: 'wm_ui',
    fontSize: size,
    height: line / size,
    fontWeight: w,
    color: c,
  );

  /// 32/40 SemiBold, tabular: amounts and balances.
  TextStyle get display =>
      _s(32, 40, FontWeight.w600, primary).copyWith(fontFeatures: tabular);

  /// 22/28 SemiBold: screen titles, liveness prompts.
  TextStyle get title => _s(22, 28, FontWeight.w600, primary);

  /// 17/24 Medium: section headings, app bar.
  TextStyle get heading => _s(17, 24, FontWeight.w500, primary);

  /// 15/22 Regular: default text.
  TextStyle get body => _s(15, 22, FontWeight.w400, primary);

  /// 13/18 Regular: hints, labels, metadata.
  TextStyle get caption => _s(13, 18, FontWeight.w400, secondary);

  /// 15/20 SemiBold: buttons.
  TextStyle get button => _s(15, 20, FontWeight.w600, primary);

  /// Body with tabular figures, for amounts in rows.
  TextStyle get amount => body.copyWith(fontFeatures: tabular);
}
