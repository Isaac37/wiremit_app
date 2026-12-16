import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import 'app_screen.dart';

/// Error with retry (dashboard, activity).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: WmSpace.xl),
        child: Column(children: [
          WmBadgeIcon(Icons.cloud_off_outlined, tone: context.colors.error),
          const Gap(WmSpace.md),
          Text('Something went wrong', style: context.text.heading),
          const Gap(WmSpace.xs),
          Text("We couldn't load your account. Check your connection and try again.",
              style: context.text.caption, textAlign: TextAlign.center),
          const Gap(WmSpace.lg),
          WmButton.secondary('Try again', icon: Icons.refresh, onPressed: onRetry),
        ]),
      );
}

/// Nothing to show yet.
class EmptyView extends StatelessWidget {
  const EmptyView(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(WmSpace.lg),
        child: Column(children: [
          Icon(Icons.inbox_outlined, size: 32, color: context.colors.textSecondary),
          const Gap(WmSpace.xs),
          Text(message, style: context.text.caption, textAlign: TextAlign.center),
        ]),
      );
}
