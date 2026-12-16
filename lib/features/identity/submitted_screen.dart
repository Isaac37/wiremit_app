import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../shared/result_view.dart';

/// End of flow B.
class SubmittedScreen extends StatelessWidget {
  const SubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) => popped ? null : context.home(),
        child: ResultView(
          title: 'Submitted',
          icon: Icons.verified_user_outlined,
          tone: context.colors.success,
          heading: "Thanks, we're checking your details",
          message: "This usually takes a few minutes. We'll let you know when it's done.",
          extra: [
            const Center(child: WmStatusChip(WmStatus.pending, label: 'In review')),
            const SizedBox(height: WmSpace.md),
            WmNotice('Your photos were sent securely and deleted from this phone.', icon: Icons.lock_outline,
                tone: context.colors.success),
          ],
          actions: [WmButton('Back to home', onPressed: () => context.home())],
        ),
      );
}
