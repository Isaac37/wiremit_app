import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'dimens.dart';
import 'pressable.dart';
import 'theme.dart';
import 'typography.dart';

/// Rounded container. [muted] is the grey block style from the wireframes.
class WmSurface extends StatelessWidget {
  const WmSurface({
    super.key,
    required this.child,
    this.muted = false,
    this.onTap,
    this.label,
    this.padding = 16,
  });

  final Widget child;
  final bool muted;
  final VoidCallback? onTap;
  final String? label;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget box(bool pressed) => AnimatedContainer(
      duration: WmMotion.of(context),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: muted || pressed ? c.surfaceMuted : c.surface,
        borderRadius: WmRadius.card,
        border: muted ? null : Border.all(color: c.border),
      ),
      child: child,
    );
    return onTap == null
        ? box(false)
        : Pressable(onTap: onTap, label: label, builder: box);
  }
}

/// Card artwork: masked or revealed number, holder, expiry, optional CVV.
class WmPaymentCard extends StatelessWidget {
  const WmPaymentCard({
    super.key,
    required this.number,
    required this.holder,
    required this.expiry,
    this.cvv,
    this.footer,
    this.spoken,
  });

  final String number, holder, expiry;
  final String? cvv, footer, spoken;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final white = t.body.copyWith(
      color: WmColors.onCard,
      fontFeatures: WmText.tabular,
    );
    return Semantics(
      label: spoken,
      excludeSemantics: spoken != null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 190),
        padding: const EdgeInsets.all(WmSpace.md + 4),
        decoration: BoxDecoration(
          borderRadius: WmRadius.card,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.colors.card,
              Color.lerp(context.colors.card, Colors.black, 0.4)!,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'wiremit',
                    style: t.heading.copyWith(color: WmColors.onCard),
                  ),
                ),
                Text(
                  'VISA',
                  style: t.button.copyWith(
                    color: WmColors.onCard,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: WmSpace.xl),
            Text(
              number,
              style: t.heading.copyWith(
                color: WmColors.onCard,
                letterSpacing: 1.5,
                fontFeatures: WmText.tabular,
              ),
            ),
            const SizedBox(height: WmSpace.lg),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: WmSpace.md,
              children: [
                Text(holder.toUpperCase(), style: white),
                Text(cvv == null ? expiry : 'CVV $cvv   $expiry', style: white),
              ],
            ),
            if (footer != null)
              Text(footer!, style: t.caption.copyWith(color: WmColors.onCard)),
          ],
        ),
      ),
    );
  }
}

/// Small card picture used inside rows.
class WmCardThumb extends StatelessWidget {
  const WmCardThumb({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 36,
    decoration: BoxDecoration(
      color: context.colors.card,
      borderRadius: WmRadius.input,
    ),
  );
}
