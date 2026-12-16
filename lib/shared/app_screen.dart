import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Standard screen: top bar, scrolling body (never clips at 200% text) and
/// actions pinned at the bottom, in thumb reach.
class AppScreen extends StatelessWidget {
  const AppScreen({super.key, required this.title, required this.children, this.onBack, this.onClose, this.actions = const []});

  final String title;
  final List<Widget> children;
  final VoidCallback? onBack, onClose;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            WmTopBar(title, onBack: onBack, onClose: onClose),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.xs, WmSpace.screen, WmSpace.lg),
                children: children,
              ),
            ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.md),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(height: WmSpace.xs), a],
                ]),
              ),
          ]),
        ),
      );
}

/// Vertical gap on the 4 pt grid.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(height: size, width: size);
}
