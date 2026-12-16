import 'package:flutter/foundation.dart';

import '../core/storage.dart';
import '../domain/models.dart';

/// Mock identity check: submit moves the status to "in review".
class IdentityRepository extends ChangeNotifier {
  IdentityRepository(this._store, {this.delay = const Duration(milliseconds: 1500)});

  final Store _store;
  final Duration delay;

  IdentityStatus status = IdentityStatus.notStarted;

  Future<void> load() async {
    final saved = await _store.read(Keys.identity);
    status = IdentityStatus.values.firstWhere((s) => s.name == saved, orElse: () => IdentityStatus.notStarted);
  }

  /// A real backend would receive the encrypted photos here.
  Future<void> submit() async {
    await Future<void>.delayed(delay);
    await set(IdentityStatus.inReview);
  }

  Future<void> set(IdentityStatus s) async {
    status = s;
    notifyListeners();
    await _store.write(Keys.identity, s.name);
  }
}
