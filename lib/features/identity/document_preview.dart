import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/services.dart';
import '../../core/format.dart';
import 'identity_controller.dart';

/// The captured or uploaded document inside the frame, ready to check.
class DocumentPreview extends StatelessWidget {
  const DocumentPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<IdentityController>();
    return WmCameraFrame(
        color: context.colors.success,
        child: flow.docIsPdf
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.picture_as_pdf_outlined, size: 40),
                  Text(flow.docName ?? '', style: context.text.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('PDF · ${Format.fileSize(flow.docSize)}', style: context.text.caption),
                ]),
              )
            : SecureImage(flow.docId!, key: ValueKey(flow.docId), label: 'Your ${flow.type.label}'),
      );
  }
}

/// Decrypts a stored photo into memory only, and shows it.
class SecureImage extends StatefulWidget {
  const SecureImage(this.id, {super.key, required this.label});
  final String id, label;

  @override
  State<SecureImage> createState() => _SecureImageState();
}

class _SecureImageState extends State<SecureImage> {
  late final Future<Uint8List> _bytes = context.services.files.read(widget.id);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
        future: _bytes,
        builder: (context, snap) => snap.hasData
            ? Image.memory(snap.data!, fit: BoxFit.cover, semanticLabel: widget.label, cacheWidth: 600)
            : const WmSkeleton(height: double.infinity),
      );
}
