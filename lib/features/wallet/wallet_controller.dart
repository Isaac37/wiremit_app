import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/validators.dart';
import '../../data/wallet_repository.dart';

enum WalletStep { checking, confirm, verifying, adding, added, notEligible, tooManyTries }

/// Flow A as a small state machine:
/// checking -> confirm -> verifying -> adding -> added,
/// or notEligible / tooManyTries.
class WalletController extends ChangeNotifier {
  WalletController(this.repo) {
    code.addListener(notifyListeners);
    start();
  }

  final WalletRepository repo;
  final code = TextEditingController();

  WalletStep step = WalletStep.checking;
  bool terms = false;
  int tries = 0;
  String? error;
  double progress = 0;
  int resendIn = 0;
  Timer? _timer;

  bool get canSubmit => step == WalletStep.confirm && terms && Validate.otp(code.text) == null;

  Future<void> start() async {
    _go(WalletStep.checking);
    tries = 0;
    if (!await repo.isEligible()) return _go(WalletStep.notEligible);
    await sendCode();
    _go(WalletStep.confirm);
  }

  Future<void> sendCode() async {
    code.clear();
    resendIn = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (--resendIn <= 0) t.cancel();
      notifyListeners();
    });
    await repo.sendCode();
  }

  void setTerms(bool v) {
    terms = v;
    notifyListeners();
  }

  Future<void> submit() async {
    error = null;
    _go(WalletStep.verifying);
    if (!await repo.verify(code.text)) {
      code.clear();
      if (++tries >= 3) return _go(WalletStep.tooManyTries);
      error = "That code didn't match. You have ${3 - tries} ${3 - tries == 1 ? 'attempt' : 'attempts'} left.";
      return _go(WalletStep.confirm);
    }
    _go(WalletStep.adding);
    await for (final p in repo.add()) {
      progress = p;
      notifyListeners();
    }
    _go(WalletStep.added);
  }

  void _go(WalletStep s) {
    step = s;
    if (s != WalletStep.confirm && s != WalletStep.verifying) _timer?.cancel();
    notifyListeners();
  }

  bool _gone = false;

  /// Async work can finish after the screen closed; ignore it then.
  @override
  void notifyListeners() {
    if (!_gone) super.notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _timer?.cancel();
    code.dispose();
    super.dispose();
  }
}
