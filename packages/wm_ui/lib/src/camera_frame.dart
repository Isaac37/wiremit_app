import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'theme.dart';

/// Framing guide around a camera preview (or placeholder).
/// [face] = oval with a progress ring; otherwise a document frame with
/// corner brackets. [color] tints the guide (idle, success, error).
class WmCameraFrame extends StatelessWidget {
  const WmCameraFrame({
    super.key,
    required this.child,
    this.face = false,
    this.progress = 0,
    this.color,
  });

  final Widget child;
  final bool face;
  final double progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = color ?? (face ? c.primary : c.textPrimary);
    final painter = _GuidePainter(
      face: face,
      progress: progress,
      color: accent,
      track: c.border,
    );
    return AspectRatio(
      aspectRatio: face ? 0.8 : 1.42,
      child: CustomPaint(
        foregroundPainter: painter,
        child: Padding(
          padding: EdgeInsets.all(face ? 10 : 0),
          child: face
              ? ClipOval(
                  child: ColoredBox(color: c.surfaceMuted, child: child),
                )
              : ClipRRect(
                  borderRadius: WmRadius.card,
                  child: ColoredBox(color: c.surfaceMuted, child: child),
                ),
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({
    required this.face,
    required this.progress,
    required this.color,
    required this.track,
  });

  final bool face;
  final double progress;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = face ? 5 : 3;
    if (face) {
      final r = (Offset.zero & size).deflate(3);
      canvas.drawOval(r, p..color = track);
      canvas.drawArc(
        r,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        p..color = color,
      );
      return;
    }
    p.color = color;
    const l = 28.0, m = 12.0;
    final w = size.width - m, h = size.height - m;
    for (final (x, y, dx, dy) in [
      (m, m, 1.0, 1.0),
      (w, m, -1.0, 1.0),
      (m, h, 1.0, -1.0),
      (w, h, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y + dy * l)
          ..lineTo(x, y)
          ..lineTo(x + dx * l, y),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.progress != progress || old.color != color;
}
