import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/format.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';

/// One activity row, read out as a single sentence by screen readers.
class ActivityTile extends StatelessWidget {
  const ActivityTile(this.row, {super.key});
  final ActivityRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: row.spoken,
      excludeSemantics: true,
      child: WmListRow(
        leading: WmAvatar(Format.initials(row.title)),
        title: row.title,
        subtitle: row.subtitle,
        trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(row.amount, style: context.text.amount.copyWith(color: row.incoming ? c.success : c.textPrimary)),
          WmStatusChip(statusChip(row.status)),
        ]),
      ),
    );
  }
}

WmStatus statusChip(ActivityStatus s) => switch (s) {
      ActivityStatus.pending => WmStatus.pending,
      ActivityStatus.paid => WmStatus.paid,
      ActivityStatus.failed => WmStatus.failed,
      ActivityStatus.cancelled => WmStatus.cancelled,
    };

/// Same shape as [ActivityTile], so loading doesn't jump.
class ActivitySkeleton extends StatelessWidget {
  const ActivitySkeleton({super.key});

  @override
  Widget build(BuildContext context) => const WmListRow(
        leading: WmSkeleton(width: 40, height: 40, round: true),
        title: '',
        trailing: WmSkeleton(width: 72),
      );
}
