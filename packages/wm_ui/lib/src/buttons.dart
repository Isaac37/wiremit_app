import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'pressable.dart';
import 'theme.dart';

enum WmButtonStyle { primary, secondary, text }

/// Primary: filled pill, 52 high. Secondary: outline pill. Text: underlined.
/// States: enabled, pressed, disabled (onPressed null), loading.
class WmButton extends StatelessWidget {
  const WmButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.style = WmButtonStyle.primary,
    this.icon,
    this.loading = false,
  });

  const WmButton.secondary(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
  }) : style = WmButtonStyle.secondary;

  const WmButton.text(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
  }) : style = WmButtonStyle.text;

  final String label;
  final VoidCallback? onPressed;
  final WmButtonStyle style;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final on = onPressed != null && !loading;
    return Pressable(
      onTap: on ? onPressed : null,
      label: loading ? '$label, in progress' : label,
      builder: (pressed) {
        final (bg, fg) = switch (style) {
          WmButtonStyle.primary when !on && !loading => (
            c.surfaceMuted,
            c.textSecondary,
          ),
          WmButtonStyle.primary => (
            pressed ? c.primaryPressed : c.primary,
            c.onPrimary,
          ),
          _ => (
            pressed ? c.surfaceMuted : Colors.transparent,
            on || loading ? c.textPrimary : c.textSecondary,
          ),
        };
        final isText = style == WmButtonStyle.text;
        return AnimatedContainer(
          duration: WmMotion.of(context),
          constraints: BoxConstraints(
            minHeight: isText ? WmSize.touch : WmSize.button,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isText ? WmSpace.sm : WmSpace.lg,
            vertical: WmSpace.sm,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: WmRadius.pill,
            border: style == WmButtonStyle.secondary
                ? Border.all(color: c.borderStrong, width: 1.5)
                : null,
          ),
          child: Row(
            mainAxisSize: isText ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else if (icon != null)
                Icon(icon, size: 20, color: fg),
              if (loading || icon != null) const SizedBox(width: WmSpace.xs),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.text.button.copyWith(
                    color: fg,
                    decoration: isText ? TextDecoration.underline : null,
                    decorationColor: fg,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 48 x 48 icon-only button.
class WmIconButton extends StatelessWidget {
  const WmIconButton(
    this.icon, {
    super.key,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onPressed,
    label: label,
    builder: (pressed) => Container(
      width: WmSize.touch,
      height: WmSize.touch,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pressed ? context.colors.surfaceMuted : null,
      ),
      child: Icon(icon, size: WmSize.icon, color: context.colors.textPrimary),
    ),
  );
}
