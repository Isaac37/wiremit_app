import 'package:material_ui/material_ui.dart';

import '../../data/dashboard_repository.dart';
import '../../core/format.dart';
import '../../domain/models.dart';

enum LoadState { loading, ready, error }

/// What one activity row shows, formatted once (not while scrolling).
class ActivityRow {
  ActivityRow(Activity a, DateTime now)
      : title = a.who,
        subtitle = '${a.what} · ${Format.activityTime(a.at, now)}',
        amount = Format.money(a.amount, signed: a.incoming),
        incoming = a.incoming,
        status = a.status,
        spoken = '${a.incoming ? 'From' : 'To'} ${a.who}, ${Format.moneySpoken(a.amount)}, '
            '${a.status.name}, ${Format.activityTime(a.at, now)}';

  final String title, subtitle, amount, spoken;
  final bool incoming;
  final ActivityStatus status;
}

/// Loads the dashboard data that Home, Cards and Activity share.
class DashboardController extends ChangeNotifier {
  DashboardController(this.repo) {
    load();
  }

  final DashboardRepository repo;

  LoadState state = LoadState.loading;
  Dashboard? data;
  List<ActivityRow> rows = const [];

  /// Pull to refresh failed but older data is still on screen.
  bool refreshFailed = false;

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final d = await repo.load();
      final now = DateTime.now();
      data = d;
      rows = [for (final a in d.activity) ActivityRow(a, now)];
      state = LoadState.ready;
      refreshFailed = false;
    } on Exception {
      if (data == null) {
        state = LoadState.error;
      } else {
        refreshFailed = true;
      }
    }
    notifyListeners();
  }
}
