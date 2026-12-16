import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Covers the app whenever it isn't in the foreground, so the app switcher
/// never shows the balance, card details or ID photos.
class PrivacyShield extends StatefulWidget {
  const PrivacyShield({super.key, required this.child});
  final Widget child;

  @override
  State<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends State<PrivacyShield> {
  late final AppLifecycleListener _listener;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onStateChange: (s) =>
          setState(() => _hidden = s != AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_hidden)
        Positioned.fill(
          child: ColoredBox(
            color: context.colors.background,
            child: Icon(
              Icons.lock_outline,
              size: 48,
              color: context.colors.primary,
            ),
          ),
        ),
    ],
  );
}
