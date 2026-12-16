import 'package:local_auth/local_auth.dart';

enum AuthResult { ok, cancelled, unavailable }

/// Biometrics with the device passcode as fallback.
class Biometrics {
  final _auth = LocalAuthentication();

  Future<AuthResult> check(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );
      return ok ? AuthResult.ok : AuthResult.cancelled;
    } on Exception {
      return AuthResult.cancelled; // cancelled, locked out or failed
    }
  }
}
