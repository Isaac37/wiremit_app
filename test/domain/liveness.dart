import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/domain/liveness.dart';

const step = Duration(milliseconds: 100); // same tick as LivenessController

/// Ticks until the session passes or fails. Returns how many times the
/// prompt changed (tick() returned true).
int runToEnd(LivenessSession s) {
  var changes = 0;
  for (var i = 0; s.phase == Phase.running && i < 1000; i++) {
    if (s.tick(step)) changes++;
  }
  return changes;
}

void main() {
  const checks = [Check.lookStraight, Check.blink, Check.turnLeft, Check.smile];

  test('passes when every pose is held', () {
    final s = LivenessSession(checks);

    final changes = runToEnd(s);

    expect(s.phase, Phase.passed);
    expect(s.fault, Fault.none);
    expect(s.progress, 1.0);
    expect(changes, checks.length); // one new prompt per check passed
  });

  test('is still on the first check before the pose is seen', () {
    final s = LivenessSession(checks)..tick(const Duration(milliseconds: 500));

    expect(s.phase, Phase.running);
    expect(s.current, Check.lookStraight);
    expect(s.progress, 0.0);
  });

  test('times out when a pose is never seen', () {
    final s = LivenessSession(
      checks,
      pose: const PoseSimulator(fault: Fault.timeout, failOn: Check.blink),
    );

    runToEnd(s);

    expect(s.phase, Phase.failed);
    expect(s.fault, Fault.timeout);
    expect(s.current, Check.blink); // failed on the check we expect
    expect(s.timeLeft, Duration.zero);
  });

  test('fails when the face does not match', () {
    final s = LivenessSession(
      checks,
      pose: const PoseSimulator(fault: Fault.mismatch, failOn: Check.blink),
    );

    runToEnd(s);

    expect(s.phase, Phase.failed);
    expect(s.fault, Fault.mismatch);
    expect(s.current, Check.blink);
  });

  test('ignores ticks once finished', () {
    final s = LivenessSession(
      checks,
      pose: const PoseSimulator(fault: Fault.mismatch, failOn: Check.blink),
    );
    runToEnd(s);

    expect(s.tick(step), isFalse);
    expect(s.phase, Phase.failed);
  });

  group('random order', () {
    test('starts with "look straight", then 3 different checks', () {
      final s = LivenessSession.random(random: Random(1));

      expect(s.checks.first, Check.lookStraight);
      expect(s.checks.length, 4);
      expect(s.checks.toSet().length, 4); // no repeats
    });

    test('the same seed gives the same order', () {
      final a = LivenessSession.random(random: Random(1)).checks;
      final b = LivenessSession.random(random: Random(1)).checks;

      expect(a, b);
    });

    test('a debug fault fails on the second check', () {
      for (final fault in [Fault.timeout, Fault.mismatch]) {
        final s = LivenessSession.random(fault: fault, random: Random(2));

        runToEnd(s);

        expect(s.phase, Phase.failed, reason: '$fault');
        expect(s.fault, fault);
        expect(s.index, 1);
      }
    });
  });
}
