import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'theme.dart';

enum WmStatus { pending, paid, active, failed, cancelled }

/// Pending = warning, Paid/Active = success, Failed = error,
/// Cancelled = text secondary. The word is always shown, never colour alone.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip(this.status, {super.key, this.label});

  final WmStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = switch (status) {
      WmStatus.pending => c.warning,
      WmStatus.paid || WmStatus.active => c.success,
      WmStatus.failed => c.error,
      WmStatus.cancelled => c.textSecondary,
    };
    final word =
        label ?? '${status.name[0].toUpperCase()}${status.name.substring(1)}';
    return WmChip(word, color: tone, fill: c.tint(tone));
  }
}

/// Plain pill. [done] adds a tick (liveness progress); [current] a primary outline.
class WmChip extends StatelessWidget {
  const WmChip(
    this.label, {
    super.key,
    this.color,
    this.fill,
    this.done = false,
    this.current = false,
  });

  final String label;
  final Color? color, fill;
  final bool done, current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = done ? c.success : (color ?? c.textPrimary);
    return Semantics(
      label: done ? '$label, done' : (current ? '$label, now' : label),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpace.sm,
          vertical: WmSpace.xxs,
        ),
        decoration: BoxDecoration(
          color: done ? c.tint(c.success) : fill,
          borderRadius: WmRadius.pill,
          border: fill != null || done
              ? null
              : Border.all(
                  color: current ? c.primary : c.borderStrong,
                  width: current ? 2 : 1,
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) Icon(Icons.check, size: 14, color: fg),
            Flexible(
              child: Text(
                label,
                style: context.text.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
