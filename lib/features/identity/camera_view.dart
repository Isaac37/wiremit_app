import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../shared/app_screen.dart';
import 'camera_session.dart';

/// What goes inside the camera frame: live preview, the no-camera
/// placeholder, or a skeleton while starting.
class CameraPreviewBox extends StatelessWidget {
  const CameraPreviewBox(this.session, {super.key});
  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final cam = session.camera;
    final size = cam?.value.previewSize;
    if (cam != null && size != null) {
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(cam)),
      );
    }
    if (session.state == Cam.none) {
      return Center(child: Text('No camera found.\nA sample image will be used.',
          textAlign: TextAlign.center, style: context.text.caption));
    }
    return const WmSkeleton(height: double.infinity);
  }
}

/// Explains why we need the camera before the system prompt, and handles
/// "denied" (ask again) and "permanently denied" (open settings).
class PermissionCard extends StatelessWidget {
  const PermissionCard(this.session, {super.key, required this.purpose, this.onUpload});
  final CameraSession session;
  final String purpose;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final blocked = session.state == Cam.blocked;
    final (title, body) = switch (session.state) {
      Cam.denied => ('Camera access was not allowed', 'You can allow it now, or upload a file instead.'),
      Cam.blocked => ('Camera is turned off for Wiremit', 'Turn on Camera for Wiremit in Settings, then come back.'),
      _ => ('Allow camera access', 'We use your camera to $purpose. Photos stay encrypted on this phone '
          'and are deleted after you submit.'),
    };
    return WmSurface(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: Alignment.centerLeft, child: Icon(Icons.photo_camera_outlined, color: context.colors.primary)),
        const Gap(WmSpace.sm),
        Text(title, style: context.text.heading),
        Text(body, style: context.text.caption),
        const Gap(WmSpace.md),
        WmButton(blocked ? 'Open settings' : 'Allow camera', onPressed: blocked ? session.openSettings : session.allow),
        if (onUpload != null) Center(child: WmButton.text('Upload a file instead', onPressed: onUpload)),
      ]),
    );
  }
}

/// True when the screen should show [PermissionCard] instead of the frame.
bool needsPermission(CameraSession s) => const [Cam.explain, Cam.denied, Cam.blocked].contains(s.state);
