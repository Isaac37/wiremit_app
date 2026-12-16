import 'package:flutter/foundation.dart';

import '../domain/liveness.dart';

/// Switches for showing the unhappy paths (Profile > Debug).
/// In memory only, so a forced failure never survives a restart.
class Debug extends ChangeNotifier {
  bool failDashboard = false;
  bool cardNotEligible = false;
  bool noCamera = false;

  /// Emulators often have no screen lock, so biometrics are "unavailable".
  bool revealWithoutLock = false;

  Fault liveness = Fault.none;

  /// Change one or more switches and refresh listeners.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }
}
