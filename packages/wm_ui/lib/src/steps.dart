import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'theme.dart';

/// "Step 1 of 3: Identity document" with segmented bars.
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.step,
    required this.label,
    this.total = 3,
  });

  final int step, total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = 'Step $step of $total: $label';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(left: i == 1 ? 0 : WmSpace.xxs),
                    decoration: BoxDecoration(
                      color: i <= step ? c.textPrimary : c.border,
                      borderRadius: WmRadius.pill,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: WmSpace.xs),
          Text(text, style: context.text.caption),
        ],
      ),
    );
  }
}

/// Thin progress bar (adding a card to the wallet).
class WmProgressBar extends StatelessWidget {
  const WmProgressBar(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: WmRadius.pill,
    child: LinearProgressIndicator(
      value: value,
      minHeight: 6,
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceMuted,
    ),
  );
}
