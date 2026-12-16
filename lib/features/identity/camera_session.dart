import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import 'placeholder.dart';

enum Cam { explain, denied, blocked, starting, ready, none }

/// Just-in-time camera permission plus the camera's lifecycle.
/// Never asks on its own: the screen explains first, then calls [allow].
class CameraSession extends ChangeNotifier {
  CameraSession({required this.front, this.forceNone = false}) {
    _life = AppLifecycleListener(onPause: _release, onResume: () {
      if (!_stopped && state != Cam.ready) start();
    });
  }

  final bool front, forceNone;
  late final AppLifecycleListener _life;
  CameraController? camera;
  Cam state = Cam.starting;
  bool _stopped = false;
  bool get stopped => _stopped;

  /// Checks permission without asking, then opens the camera if allowed.
  Future<void> start() async {
    _stopped = false;
    final status = await Permission.camera.status;
    if (status.isGranted) return _open();
    _set(status.isPermanentlyDenied || status.isRestricted ? Cam.blocked : Cam.explain);
  }

  Future<void> allow() async {
    final status = await Permission.camera.request();
    if (status.isGranted) return _open();
    _set(status.isPermanentlyDenied ? Cam.blocked : Cam.denied);
  }

  Future<void> openSettings() => openAppSettings();

  Future<void> _open() async {
    _set(Cam.starting);
    final cameras = forceNone ? <CameraDescription>[] : await availableCameras().catchError((_) => <CameraDescription>[]);
    if (cameras.isEmpty) return _set(Cam.none); // simulator: placeholder preview
    final want = front ? CameraLensDirection.front : CameraLensDirection.back;
    final cam = CameraController(cameras.firstWhere((c) => c.lensDirection == want, orElse: () => cameras.first),
        ResolutionPreset.high, enableAudio: false);
    try {
      await cam.initialize();
    } on CameraException {
      return _set(Cam.none); // camera busy or broken: fall back to placeholder
    }
    if (_gone) return cam.dispose();
    camera = cam;
    _set(Cam.ready);
  }

  /// Returns the photo bytes. The plugin's temp JPEG is deleted at once, so
  /// the only copy left is the encrypted one the caller saves.
  Future<Uint8List> capture(String label) async {
    final cam = camera;
    if (cam == null) return placeholderPhoto(label);
    final file = await cam.takePicture();
    final bytes = await file.readAsBytes();
    await File(file.path).delete().catchError((_) => File(file.path));
    return bytes;
  }

  /// Frees the camera (backgrounded, or not needed any more).
  void stop() {
    _stopped = true;
    _release();
  }

  void _release() {
    camera?.dispose();
    camera = null;
    if (state == Cam.ready) _set(Cam.starting);
  }

  bool _gone = false;

  void _set(Cam s) {
    state = s;
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _life.dispose();
    _release();
    super.dispose();
  }
}
