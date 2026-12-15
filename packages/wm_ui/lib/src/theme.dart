import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'typography.dart';

/// Gives every component the active colours and type.
class WmTheme extends InheritedWidget {
  const WmTheme({super.key, required this.colors, required super.child});

  final WmColors colors;

  WmText get text => WmText(colors.textPrimary, colors.textSecondary);

  static WmTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WmTheme>()!;

  @override
  bool updateShouldNotify(WmTheme old) => old.colors != colors;
}

extension WmContext on BuildContext {
  WmColors get colors => WmTheme.of(this).colors;
  WmText get text => WmTheme.of(this).text;
}
