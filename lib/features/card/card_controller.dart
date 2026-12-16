import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../core/biometrics.dart';
import '../../domain/models.dart';

/// Card screen logic: reveal details behind biometrics, auto-hide after
/// 30 s or when the app leaves the foreground, freeze and payment toggles.
class CardController extends ChangeNotifier {
  CardController(this.s) {
    _lifecycle = AppLifecycleListener(onHide: hide);
  }

  final Services s;
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  CardSecrets? secrets; // only in memory, only while shown
  int secondsLeft = 0;
  bool busy = false, frozen = false, contactless = true, online = true;
  String? message;

  Future<void> toggleReveal() async {
    if (secrets != null) {
      hide();
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    var result = await s.biometrics.check("Confirm it's you to see your card details");
    if (result == AuthResult.unavailable && s.debug.revealWithoutLock) result = AuthResult.ok;
    if (result == AuthResult.ok) {
      secrets = await s.wallet.secrets();
      secondsLeft = 30;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        secondsLeft--;
        secondsLeft <= 0 ? hide() : notifyListeners();
      });
    } else if (result == AuthResult.unavailable) {
      message = 'Set up a screen lock on this phone to see card details.';
    }
    busy = false;
    notifyListeners();
  }

  void hide() {
    _timer?.cancel();
    secrets = null;
    notifyListeners();
  }

  void toggle({bool? freeze, bool? tap, bool? web}) {
    frozen = freeze ?? frozen;
    contactless = tap ?? contactless;
    online = web ?? online;
    if (frozen) hide();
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
    _lifecycle.dispose();
    super.dispose();
  }
}
