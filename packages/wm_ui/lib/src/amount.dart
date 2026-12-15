import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'theme.dart';

/// Amount in tabular figures. Takes formatted text plus a spoken form.
/// States: shown, hidden (bullets), large (display) or small (row).
class WmAmount extends StatelessWidget {
  const WmAmount(
    this.text, {
    super.key,
    this.spoken,
    this.hidden = false,
    this.large = true,
    this.color,
  });

  final String text;
  final String? spoken;
  final bool hidden;
  final bool large;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = (large ? context.text.display : context.text.amount).copyWith(
      color: color,
    );
    final shown = hidden ? '${text.split(' ').first} ••••••' : text;
    return Semantics(
      label: hidden ? 'Amount hidden' : (spoken ?? text),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: WmMotion.of(context),
        child: Text(shown, key: ValueKey(hidden), style: style),
      ),
    );
  }
}
