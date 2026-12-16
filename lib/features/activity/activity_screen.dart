import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../shared/state_views.dart';
import '../dashboard/dashboard_controller.dart';
import 'activity_tile.dart';

/// All 1,000 items. ListView.builder builds only visible rows, and rows
/// are stateless with pre-formatted text, so scrolling stays at 60 fps.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final rows = c.rows;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: c.refresh,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: WmSpace.screen),
          itemCount: switch (c.state) {
            LoadState.ready => rows.isEmpty ? 2 : rows.length + 1,
            LoadState.loading => 9,
            LoadState.error => 2,
          },
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: WmSpace.md),
                child: Semantics(header: true, child: Text('Activity', style: context.text.title)),
              );
            }
            return switch (c.state) {
              LoadState.loading => const ActivitySkeleton(),
              LoadState.error => ErrorView(onRetry: c.load),
              LoadState.ready => rows.isEmpty
                  ? const EmptyView('Money you send and receive will show here.')
                  : ActivityTile(rows[i - 1]),
            };
          },
        ),
      ),
    );
  }
}
