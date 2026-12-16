import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:wiremit_app/app/services.dart';
import 'package:wiremit_app/core/debug.dart';
import 'package:wiremit_app/core/storage.dart';
import 'package:wiremit_app/data/dashboard_repository.dart';
import 'package:wiremit_app/data/identity_repository.dart';
import 'package:wiremit_app/data/wallet_repository.dart';

/// Store kept in a map: tests can't reach the phone's secure storage.
class MemoryStore extends Store {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Serves the real mock JSON from disk, so no isolate or platform channel
/// is needed inside a widget test.
class FileBundle extends CachingAssetBundle {
  final _json = File('assets/mock/dashboard.json').readAsStringSync();

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(_json));

  @override
  Future<String> loadString(String key, {bool cache = true}) async => _json;
}

/// Real services with test doubles for storage and assets.
Services testServices({bool failDashboard = false}) {
  final store = MemoryStore();
  final debug = Debug()..failDashboard = failDashboard;
  return Services(
    store: store,
    debug: debug,
    dashboard: DashboardRepository(
      debug,
      bundle: FileBundle(),
      inIsolate: false,
    ),
    wallet: WalletRepository(store, debug),
    identity: IdentityRepository(store),
  );
}

/// Longer than the repository's simulated 1.2 s delay.
const loadTime = Duration(seconds: 2);
