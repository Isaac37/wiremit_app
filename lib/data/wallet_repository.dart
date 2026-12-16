import 'package:flutter/foundation.dart';

import '../core/debug.dart';
import '../core/storage.dart';
import '../domain/models.dart';

/// Mock Apple Pay / Google Pay provisioning plus the card's secret details.
class WalletRepository extends ChangeNotifier {
  WalletRepository(this._store, this.debug, {this.step = const Duration(milliseconds: 700)});

  final Store _store;
  final Debug debug;
  final Duration step;

  bool inWallet = false;

  Future<void> load() async {
    inWallet = await _store.read(Keys.inWallet) == 'true';
  }

  Future<bool> isEligible() async {
    await Future<void>.delayed(step);
    return !debug.cardNotEligible;
  }

  Future<void> sendCode() => Future<void>.delayed(step);

  /// Any 6 digits work except 000000.
  Future<bool> verify(String code) async {
    await Future<void>.delayed(step);
    return code.length == 6 && code != '000000';
  }

  /// Emits progress 0..1, then remembers the card is in the wallet.
  Stream<double> add() async* {
    for (var i = 1; i <= 4; i++) {
      await Future<void>.delayed(step);
      yield i / 4;
    }
    await _setInWallet(true);
  }

  Future<void> reset() => _setInWallet(false);

  Future<void> _setInWallet(bool v) async {
    inWallet = v;
    notifyListeners();
    await _store.write(Keys.inWallet, '$v');
  }

  /// Only called after biometrics. A test number that fails the Luhn check.
  Future<CardSecrets> secrets() async => const CardSecrets('4000000000004417', '382');
}
