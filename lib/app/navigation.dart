import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// 200 ms ease-out fade; instant when reduce motion is on.
class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute(Widget page, {super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (context, animation, _, child) =>
            WmMotion.reduced(context)
            ? child
            : FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: WmMotion.curve,
                ),
                child: child,
              ),
      );
}

extension Nav on BuildContext {
  Future<T?> open<T>(Widget page, {String? name}) =>
      Navigator.of(this)
          .push<T>(FadeRoute(page, settings: RouteSettings(name: name)));

  void replace(Widget page, {String? name}) => Navigator.of(
    this,
  ).pushReplacement(FadeRoute<void>(page, settings: RouteSettings(name: name)));

  void back<T>([T? result]) => Navigator.of(this).pop(result);

  void home() => Navigator.of(this).popUntil((r) => r.isFirst);

  void backTo(String name) =>
      Navigator.of(this).popUntil((r) => r.settings.name == name || r.isFirst);
}
