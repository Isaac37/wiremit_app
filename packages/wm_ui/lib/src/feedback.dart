import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'theme.dart';

/// Inline message: icon, text, optional action. [tone] colours the icon and
/// fill (null = neutral outline).
class WmNotice extends StatelessWidget {
  const WmNotice(
    this.message, {
    super.key,
    this.icon = Icons.info_outline,
    this.tone,
    this.title,
    this.action,
  });

  final String message;
  final String? title;
  final IconData icon;
  final Color? tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          WmSpace.md,
          WmSpace.sm,
          WmSpace.xs,
          WmSpace.sm,
        ),
        decoration: BoxDecoration(
          color: tone == null ? c.surface : c.tint(tone!),
          borderRadius: WmRadius.card,
          border: tone == null ? Border.all(color: c.border) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: tone ?? c.textPrimary),
            const SizedBox(width: WmSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: t.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  Text(message, style: title == null ? t.body : t.caption),
                ],
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

/// Grey placeholder that pulses gently; still when reduce motion is on.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.round = false,
  });

  final double? width;
  final double height;
  final bool round;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WmMotion.reduced(context) ? _pulse.stop() : _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.5).animate(_pulse),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: context.colors.surfaceMuted,
          borderRadius: widget.round ? null : WmRadius.input,
          shape: widget.round ? BoxShape.circle : BoxShape.rectangle,
        ),
      ),
    ),
  );
}

/// Big icon in a tinted circle (result screens).
class WmBadgeIcon extends StatelessWidget {
  const WmBadgeIcon(this.icon, {super.key, required this.tone});

  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 44,
    backgroundColor: context.colors.tint(tone),
    child: Icon(icon, size: 44, color: tone),
  );
}
