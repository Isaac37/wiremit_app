import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/liveness.dart';

/// Runs a [LivenessSession] on a 100 ms timer and reports what changed.
class LivenessController extends ChangeNotifier {
  LivenessController({required this.fault, required this.onPrompt, required this.onPass, required this.onFail});

  final Fault fault;
  final void Function(Check next) onPrompt;
  final VoidCallback onPass;
  final void Function(LivenessSession s) onFail;

  LivenessSession? session; // null = not started yet
  Timer? _timer;
  static const _tick = Duration(milliseconds: 100);

  bool get running => session?.phase == Phase.running;

  void start() {
    final s = session = LivenessSession.random(fault: fault);
    onPrompt(s.current);
    _timer?.cancel();
    _timer = Timer.periodic(_tick, (_) {
      if (s.tick(_tick) && s.phase == Phase.running) onPrompt(s.current);
      if (s.phase != Phase.running) {
        _timer?.cancel();
        s.phase == Phase.passed ? onPass() : onFail(s);
      }
      notifyListeners();
    });
    notifyListeners();
  }

  /// Back to the intro (e.g. the app went to the background mid-check).
  void reset() {
    _timer?.cancel();
    session = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
