import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/services.dart';
import '../../core/debug.dart';
import '../../domain/liveness.dart';
import '../../domain/models.dart';

/// Debug switches for demoing the unhappy paths (debug builds only).
class DebugPanel extends StatelessWidget {
  const DebugPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final d = context.watch<Debug>();
    Widget toggle(String title, bool value, void Function(bool) set) =>
        SwitchListTile(title: Text(title, style: context.text.body), value: value, contentPadding: EdgeInsets.zero,
            onChanged: (v) => d.update(() => set(v)));
    return WmSurface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Debug switches', style: context.text.heading),
          toggle('Dashboard fails to load', d.failDashboard, (v) => d.failDashboard = v),
          toggle('Card not eligible for wallet', d.cardNotEligible, (v) => d.cardNotEligible = v),
          toggle('No camera (simulator mode)', d.noCamera, (v) => d.noCamera = v),
          toggle('Reveal card without screen lock', d.revealWithoutLock, (v) => d.revealWithoutLock = v),
          Text('Liveness check', style: context.text.caption),
          const SizedBox(height: WmSpace.xs),
          WmSegmented<Fault>(
            options: const {Fault.none: 'Pass', Fault.timeout: 'Time out', Fault.mismatch: 'Fail'},
            value: d.liveness,
            onChanged: (v) => d.update(() => d.liveness = v),
          ),
          Wrap(spacing: WmSpace.xs, children: [
            WmButton.text('Remove card from wallet', onPressed: s.wallet.reset),
            WmButton.text('Reset identity', onPressed: () => s.identity.set(IdentityStatus.notStarted)),
            WmButton.text('Approve identity', onPressed: () => s.identity.set(IdentityStatus.verified)),
          ]),
        ]),
    );
  }
}
