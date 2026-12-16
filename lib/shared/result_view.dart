import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import 'app_screen.dart';

/// One layout for every outcome screen: Card added, wallet failure,
/// Liveness failed and Submitted. Big tinted icon, title, message, extras,
/// and the next actions.
class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.title,
    required this.icon,
    required this.tone,
    required this.heading,
    required this.message,
    required this.actions,
    this.extra = const [],
    this.onClose,
  });

  final String title, heading, message;
  final IconData icon;
  final Color tone;
  final List<Widget> actions, extra;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => AppScreen(
        title: title,
        onClose: onClose,
        actions: actions,
        children: [
          const Gap(WmSpace.lg),
          Center(child: WmBadgeIcon(icon, tone: tone)),
          const Gap(WmSpace.lg),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(heading, style: context.text.title, textAlign: TextAlign.center),
          ),
          const Gap(WmSpace.xs),
          Text(message, style: context.text.body.copyWith(color: context.colors.textSecondary), textAlign: TextAlign.center),
          const Gap(WmSpace.lg),
          ...extra,
        ],
      );
}
