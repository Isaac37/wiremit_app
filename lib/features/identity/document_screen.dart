import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/services.dart';
import '../../domain/models.dart';
import '../../shared/app_screen.dart';
import 'camera_session.dart';
import 'camera_view.dart';
import 'document_preview.dart';
import 'identity_controller.dart';
import 'identity_flow.dart';
import 'liveness_screen.dart';
import 'picker.dart';

/// Screen 4: pick the document type, photograph it in the frame, or upload.
class DocumentScreen extends StatefulWidget {
  const DocumentScreen({super.key});

  @override
  State<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends State<DocumentScreen> {
  late final cam = CameraSession(front: false, forceNone: context.services.debug.noCamera)..start();
  late final flow = context.read<IdentityController>();

  // Retake (here or from Review) clears the photo: switch the camera back on.
  void _restart() {
    if (flow.docId == null && cam.stopped) cam.start();
  }

  @override
  void initState() {
    super.initState();
    flow.addListener(_restart);
  }

  @override
  void dispose() {
    flow.removeListener(_restart);
    cam.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (await flow.saveDocument(await cam.capture(flow.type.label.toUpperCase()))) cam.stop();
  }

  Future<void> _upload() async {
    final picked = await pickDocument();
    if (picked != null && await flow.saveDocument(picked.$2, name: picked.$1)) cam.stop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: cam, // the controller is watched below
        builder: (context, _) {
          context.watch<IdentityController>();
          final hasDoc = flow.docId != null;
          return AppScreen(
            title: 'Verify identity',
            onBack: () => context.back(),
            actions: hasDoc
                ? [
                    WmButton(flow.docIsPdf ? 'Use this file' : 'Use this photo',
                        onPressed: () => context.open(withFlow(flow, const LivenessScreen()))),
                    WmButton.secondary('Retake', onPressed: flow.clearDocument),
                  ]
                : [
                    Row(children: [
                      Expanded(child: WmButton.text('Upload a file', icon: Icons.upload_file, onPressed: _upload)),
                      FloatingActionButton.large(
                        onPressed: cam.state == Cam.ready || cam.state == Cam.none ? _capture : null,
                        tooltip: 'Take photo',
                        child: const Icon(Icons.photo_camera_outlined),
                      ),
                      const Expanded(child: SizedBox()),
                    ]),
                  ],
            children: [
              const WmStepIndicator(step: 1, label: 'Identity document'),
              const Gap(WmSpace.md),
              WmSegmented<DocumentType>(
                options: {for (final d in DocumentType.values) d: d.label},
                value: flow.type,
                onChanged: flow.setType,
              ),
              const Gap(WmSpace.md),
              if (hasDoc)
                const DocumentPreview()
              else if (needsPermission(cam))
                PermissionCard(cam, purpose: 'photograph your document', onUpload: _upload)
              else
                WmCameraFrame(child: CameraPreviewBox(cam)),
              const Gap(WmSpace.md),
              if (flow.error != null) WmNotice(flow.error!, icon: Icons.error_outline, tone: context.colors.error),
              if (!hasDoc) ...const [
                Text('Fit the photo page inside the frame', textAlign: TextAlign.center),
                Gap(WmSpace.sm),
                Wrap(alignment: WrapAlignment.center, spacing: WmSpace.xs, children: [
                  WmChip('No glare'), WmChip('All corners visible'), WmChip('In focus'),
                ]),
              ],
            ],
          );
        },
      );
}
