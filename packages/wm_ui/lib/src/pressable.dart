import 'package:material_ui/material_ui.dart';

import 'dimens.dart';

/// Shared tap behaviour: pressed state, button semantics, 48 x 48 minimum.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.label,
    this.selected,
  });

  final VoidCallback? onTap;
  final Widget Function(bool pressed) builder;

  /// Spoken label; when set, the child's own semantics are replaced.
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: WmSize.touch,
            minHeight: WmSize.touch,
          ),
          child: widget.builder(_down && enabled),
        ),
      ),
    );
  }
}
