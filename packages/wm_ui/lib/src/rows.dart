import 'package:material_ui/material_ui.dart';

import 'card.dart';
import 'chips.dart';
import 'dimens.dart';
import 'theme.dart';

/// Leading, title/subtitle, trailing. Grows with text size; never clips.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: WmSpace.sm)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.body),
                if (subtitle != null)
                  Text(subtitle!, style: context.text.caption),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: WmSpace.sm),
            trailing!,
          ],
        ],
      ),
    );
    return onTap == null
        ? row
        : InkWell(onTap: onTap, borderRadius: WmRadius.input, child: row);
  }
}

/// "Wiremit Visa •••• 4417   [Not in wallet]".
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.title,
    required this.number,
    required this.status,
    this.active = false,
    this.onTap,
  });

  final String title, number, status;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => WmSurface(
    muted: true,
    onTap: onTap,
    label: '$title ${number.replaceAll('•', '')}, $status',
    child: Row(
      children: [
        const WmCardThumb(),
        const SizedBox(width: WmSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.body),
              Text(number, style: context.text.caption),
            ],
          ),
        ),
        Flexible(
          child: WmStatusChip(
            active ? WmStatus.active : WmStatus.cancelled,
            label: status,
          ),
        ),
      ],
    ),
  );
}

/// "Recent activity            See all".
class WmSectionHeader extends StatelessWidget {
  const WmSectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.text.heading),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          child: Text(
            action!,
            style: context.text.caption.copyWith(
              color: context.colors.textPrimary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
    ],
  );
}

/// Initials in a circle.
class WmAvatar extends StatelessWidget {
  const WmAvatar(this.initials, {super.key, this.size = 40});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: context.colors.surfaceMuted,
    child: Text(
      initials,
      textScaler: TextScaler.noScaling,
      style: context.text.caption.copyWith(
        color: context.colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
