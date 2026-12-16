import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/debug.dart';
import '../domain/models.dart';
import 'dto.dart';

/// Loads the bundled JSON as if from a server: simulated delay, optional
/// forced failure, and parsing of the 1,000 items off the UI thread.
class DashboardRepository {
  DashboardRepository(this.debug, {AssetBundle? bundle, this.delay = const Duration(milliseconds: 1200), this.inIsolate = true})
      : _bundle = bundle ?? rootBundle;

  final Debug debug;
  final AssetBundle _bundle;
  final Duration delay;

  /// Widget tests turn this off: isolates don't run inside fake async.
  final bool inIsolate;

  Future<Dashboard> load() async {
    final raw = await _bundle.loadString('assets/mock/dashboard.json', cache: false);
    await Future<void>.delayed(delay);
    if (debug.failDashboard) throw Exception('Simulated failure');
    final data = inIsolate ? await compute(parseDashboard, raw) : parseDashboard(raw);
    return _freshen(data, DateTime.now());
  }

  /// The mock is anchored to a fixed date: shift it so the newest item is
  /// "today", and mark the balance as just fetched.
  Dashboard _freshen(Dashboard d, DateTime now) {
    final newest = d.activity.first.at.toLocal();
    final shift = DateTime(now.year, now.month, now.day).difference(DateTime(newest.year, newest.month, newest.day));
    return Dashboard(
      customer: d.customer,
      balance: d.balance,
      updatedAt: now,
      card: d.card,
      activity: [
        for (final a in d.activity)
          Activity(id: a.id, who: a.who, what: a.what, amount: a.amount, status: a.status, at: a.at.add(shift)),
      ],
    );
  }
}

Dashboard parseDashboard(String raw) => dashboardFromJson(jsonDecode(raw) as Map<String, dynamic>);
