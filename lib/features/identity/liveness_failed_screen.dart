import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../domain/liveness.dart';
import '../../shared/result_view.dart';

/// Undrawn screen "Liveness failed": what happened, advice for this check,
/// and "Try again" first. Pops true (retry) or false (cancel).
class LivenessFailedScreen extends StatelessWidget {
  const LivenessFailedScreen(this.check, this.fault, {super.key});
  final Check check;
  final Fault fault;

  @override
  Widget build(BuildContext context) {
    final tips = [
      'Face a window or bright lamp so your face is evenly lit.',
      'Take off glasses, hats or anything covering your face.',
      switch (check) {
        Check.turnLeft || Check.turnRight => 'Turn slowly and hold until the ring moves on.',
        Check.blink => 'Close your eyes fully for a moment.',
        Check.smile => 'A clear, open smile works best.',
        Check.lookStraight => 'Keep your whole face inside the oval.',
      },
    ];
    return ResultView(
      title: 'Selfie check',
      onClose: () => context.back(false),
      // Warning, not error: nothing is wrong with the customer.
      icon: Icons.face_retouching_off,
      tone: context.colors.warning,
      heading: "We couldn't confirm it's you",
      message: fault == Fault.timeout
          ? "We didn't see \"${check.label.toLowerCase()}\" in time."
          : 'Something looked wrong during "${check.label.toLowerCase()}", like glare or a second face.',
      extra: [
        WmSurface(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Before you try again', style: context.text.heading),
            for (final tip in tips) WmListRow(leading: Icon(Icons.check, color: context.colors.success), title: tip),
          ]),
        ),
      ],
      actions: [
        WmButton('Try again', icon: Icons.refresh, onPressed: () => context.back(true)),
        WmButton.text('Cancel verification', onPressed: () => context.back(false)),
      ],
    );
  }
}
