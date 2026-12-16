import 'dart:math';

/// Liveness check sequence. Pure Dart and clock-free: the caller passes
/// elapsed time to [LivenessSession.tick], so tests run without timers.
enum Check {
  lookStraight('Look straight', 'Look straight at the camera'),
  blink('Blink', 'Blink slowly'),
  turnLeft('Turn left', 'Turn your head slowly to the left'),
  turnRight('Turn right', 'Turn your head slowly to the right'),
  smile('Smile', 'Give us a smile');

  const Check(this.label, this.prompt);
  final String label, prompt;
}

enum Fault { none, timeout, mismatch }

enum Phase { running, passed, failed }

/// Simulated face analyser: sees the pose after [reaction], unless told to
/// fail on [failOn] (by never seeing it, or by reporting a mismatch).
class PoseSimulator {
  const PoseSimulator({
    this.fault = Fault.none,
    this.failOn,
    this.reaction = const Duration(milliseconds: 900),
  });
  final Fault fault;
  final Check? failOn;
  final Duration reaction;

  /// true = holding the pose, false = not yet, null = mismatch.
  bool? read(Check check, Duration since) {
    final failing = fault != Fault.none && check == failOn;
    if (failing && fault == Fault.timeout) return false;
    if (since < reaction) return false;
    return failing ? null : true;
  }
}

class LivenessSession {
  LivenessSession(
    this.checks, {
    this.pose = const PoseSimulator(),
    this.hold = const Duration(milliseconds: 1200),
    this.timeout = const Duration(seconds: 8),
  });

  /// "Look straight" first (it finds the face), then 3 of the rest, shuffled.
  /// A simulated fault lands on the second check.
  factory LivenessSession.random({Fault fault = Fault.none, Random? random}) {
    final rest = [...Check.values.skip(1)]..shuffle(random);
    final checks = [Check.lookStraight, ...rest.take(3)];
    return LivenessSession(
      checks,
      pose: PoseSimulator(fault: fault, failOn: checks[1]),
    );
  }

  final List<Check> checks;
  final PoseSimulator pose;
  final Duration hold, timeout;

  int index = 0;
  Phase phase = Phase.running;
  Fault fault = Fault.none;
  Duration _inCheck = Duration.zero, _held = Duration.zero;

  Check get current => checks[index];
  bool done(int i) => i < index || phase == Phase.passed;
  Duration get timeLeft => timeout - _inCheck;

  /// 0..1 across the whole session (drives the ring).
  double get progress => phase == Phase.passed
      ? 1.0
      : (index + (_held.inMilliseconds / hold.inMilliseconds).clamp(0.0, 1.0)) /
            checks.length;

  /// Advances time. Returns true when the current check just changed
  /// (passed, so a new prompt should be announced).
  bool tick(Duration dt) {
    if (phase != Phase.running) return false;
    _inCheck += dt;
    final reading = pose.read(current, _inCheck);
    if (reading == null) return _fail(Fault.mismatch);
    _held = reading ? _held + dt : Duration.zero;
    if (_held >= hold) {
      if (index == checks.length - 1) {
        phase = Phase.passed;
      } else {
        index++;
        _inCheck = _held = Duration.zero;
      }
      return true;
    }
    if (_inCheck >= timeout) return _fail(Fault.timeout);
    return false;
  }

  bool _fail(Fault why) {
    phase = Phase.failed;
    fault = why;
    return false;
  }
}
