import 'dart:typed_data';
import 'dart:ui' as ui;

/// A clearly labelled sample "photo" for devices with no camera
/// (simulators), so the identity flow can still be completed.
Future<Uint8List> placeholderPhoto(String label) async {
  const w = 640.0, h = 450.0;
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec);
  canvas.drawRect(const ui.Rect.fromLTWH(0, 0, w, h), ui.Paint()..color = const ui.Color(0xFFE3E8E5));
  canvas.drawRRect(
    ui.RRect.fromLTRBR(40, 40, w - 40, h - 40, const ui.Radius.circular(16)),
    ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = const ui.Color(0xFF7C8782),
  );
  final text = (ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: ui.TextAlign.center, fontSize: 28))
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF111A16)))
        ..addText('SAMPLE · $label'))
      .build()
    ..layout(const ui.ParagraphConstraints(width: w));
  canvas.drawParagraph(text, const ui.Offset(0, h / 2 - 16));
  final image = await rec.endRecording().toImage(w.toInt(), h.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}
