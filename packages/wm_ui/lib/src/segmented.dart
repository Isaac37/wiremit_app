import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'pressable.dart';
import 'theme.dart';

/// Pill segmented control. Segments grow to two lines at large text sizes.
class WmSegmented<T> extends StatelessWidget {
  const WmSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Value -> label, in display order.
  final Map<T, String> options;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(WmSpace.xxs),
      decoration: BoxDecoration(
        borderRadius: WmRadius.pill,
        border: Border.all(color: c.borderStrong),
        color: c.surface,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final MapEntry(key: v, value: label) in options.entries)
              Expanded(
                child: Pressable(
                  onTap: onChanged == null ? null : () => onChanged!(v),
                  selected: v == value,
                  label: label,
                  builder: (pressed) => AnimatedContainer(
                    duration: WmMotion.of(context),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(WmSpace.xs),
                    decoration: BoxDecoration(
                      borderRadius: WmRadius.pill,
                      color: v == value
                          ? c.textPrimary
                          : (pressed ? c.surfaceMuted : null),
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.text.button.copyWith(
                        color: v == value ? c.surface : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
