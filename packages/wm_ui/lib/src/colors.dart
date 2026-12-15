import 'package:material_ui/material_ui.dart';

/// Semantic colour roles. Screens never use raw colours.
/// Every text/background pair is checked for WCAG AA in test/contrast_test.dart.
class WmColors {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.success,
    required this.warning,
    required this.error,
    required this.card,
  });

  final Color primary, primaryPressed, onPrimary;
  final Color background, surface, surfaceMuted;
  final Color textPrimary, textSecondary;
  final Color border, borderStrong;
  final Color success, warning, error;

  /// Payment card artwork. Dark in both themes, like a real card.
  final Color card;

  static const onCard = Color(0xFFFFFFFF);

  /// Soft fill behind a status colour (chips, icons). Keeps >= 4.5:1.
  Color tint(Color tone) =>
      Color.alphaBlend(tone.withValues(alpha: 0.14), surface);

  static const light = WmColors(
    primary: Color(0xFF0B7A4B),
    primaryPressed: Color(0xFF085C38),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEBEFED),
    textPrimary: Color(0xFF111A16),
    textSecondary: Color(0xFF4F5B55),
    border: Color(0xFFD3DAD6),
    borderStrong: Color(0xFF7C8782),
    success: Color(0xFF13723F),
    warning: Color(0xFF8A5300),
    error: Color(0xFFB42318),
    card: Color(0xFF12241B),
  );

  static const dark = WmColors(
    primary: Color(0xFF4FC48C),
    primaryPressed: Color(0xFF3BA674),
    onPrimary: Color(0xFF05170E),
    background: Color(0xFF0C1210),
    surface: Color(0xFF151D19),
    surfaceMuted: Color(0xFF1F2924),
    textPrimary: Color(0xFFE9EFEC),
    textSecondary: Color(0xFFA2AFA8),
    border: Color(0xFF2A3530),
    borderStrong: Color(0xFF6F7C75),
    success: Color(0xFF5CCF8F),
    warning: Color(0xFFF0B54A),
    error: Color(0xFFFF8A7A),
    card: Color(0xFF1B3427),
  );
}
