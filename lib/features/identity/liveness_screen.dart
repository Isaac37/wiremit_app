import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/services.dart';
import '../../domain/liveness.dart';
import '../../shared/app_screen.dart';
import 'camera_session.dart';
import 'camera_view.dart';
import 'identity_controller.dart';
import 'identity_flow.dart';
import 'liveness_controller.dart';
import 'liveness_failed_screen.dart';
import 'review_screen.dart';

/// Screen 5: face oval over the front camera, guided checks in random
/// order. Each prompt is announced; each passed check gives a haptic tick.
class LivenessScreen extends StatefulWidget {
  const LivenessScreen({super.key});

  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> {
  late final s = context.services;
  late final flow = context.read<IdentityController>();
  late final cam = CameraSession(front: true, forceNone: s.debug.noCamera)..start();
  late final live = LivenessController(fault: s.debug.liveness, onPrompt: _prompt, onPass: _pass, onFail: _fail);
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: live.reset); // never fail someone for switching apps
  }

  void _prompt(Check next) {
    if (live.session?.index != 0) HapticFeedback.mediumImpact();
    SemanticsService.sendAnnouncement(View.of(context), next.prompt, TextDirection.ltr);
  }

  Future<void> _pass() async {
    HapticFeedback.mediumImpact();
    await flow.saveSelfie(await cam.capture('SELFIE'));
    if (mounted) context.replace(withFlow(flow, const ReviewScreen()));
  }

  Future<void> _fail(LivenessSession session) async {
    HapticFeedback.heavyImpact();
    final retry = await context.open<bool>(LivenessFailedScreen(session.checks[session.index], session.fault));
    if (!mounted) return;
    retry == true ? live.start() : context.home(); // home = abandon, photos deleted
  }

  @override
  void dispose() {
    _life.dispose();
    live.dispose();
    cam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([cam, live]),
        builder: (context, _) {
          final session = live.session;
          final running = live.running;
          return AppScreen(
            title: 'Selfie check',
            onClose: () => context.back(),
            actions: [
              if (!running && session?.phase != Phase.passed && !needsPermission(cam))
                WmButton('Start selfie check', onPressed: cam.state == Cam.ready || cam.state == Cam.none ? live.start : null),
            ],
            children: [
              const WmStepIndicator(step: 2, label: 'Liveness'),
              const Gap(WmSpace.lg),
              if (needsPermission(cam))
                PermissionCard(cam, purpose: "check it's really you")
              else
                Center(
                  child: SizedBox(width: 240, child: WmCameraFrame(face: true, progress: session?.progress ?? 0, child: CameraPreviewBox(cam))),
                ),
              const Gap(WmSpace.lg),
              Text(running ? session!.current.prompt : 'Get ready for a quick selfie',
                  style: context.text.title, textAlign: TextAlign.center),
              Text(running && session!.timeLeft.inSeconds < 4 ? 'Still there? Hold the pose until the ring moves.'
                  : 'Good light, no glasses or hat', style: context.text.caption, textAlign: TextAlign.center),
              const Gap(WmSpace.md),
              if (session != null)
                Wrap(alignment: WrapAlignment.center, spacing: WmSpace.xs, runSpacing: WmSpace.xs, children: [
                  for (final (i, check) in session.checks.indexed)
                    WmChip(check.label, done: session.done(i), current: running && i == session.index),
                ]),
            ],
          );
        },
      );
}
