import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

double ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', WmColors.light),
    ('dark', WmColors.dark),
  ]) {
    test('$name: text on every background >= 4.5:1', () {
      for (final bg in [c.background, c.surface, c.surfaceMuted]) {
        for (final fg in [
          c.textPrimary,
          c.textSecondary,
          c.primary,
          c.success,
          c.warning,
          c.error,
        ]) {
          expect(ratio(fg, bg), greaterThanOrEqualTo(4.5));
        }
      }
    });

    test('$name: buttons, card and chips >= 4.5:1', () {
      expect(ratio(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      expect(ratio(c.onPrimary, c.primaryPressed), greaterThanOrEqualTo(4.5));
      expect(ratio(WmColors.onCard, c.card), greaterThanOrEqualTo(4.5));
      expect(
        ratio(c.surface, c.textPrimary),
        greaterThanOrEqualTo(4.5),
      ); // selected segment
      for (final tone in [c.success, c.warning, c.error, c.textSecondary]) {
        expect(ratio(tone, c.tint(tone)), greaterThanOrEqualTo(4.5));
      }
    });

    test('$name: control borders >= 3:1', () {
      expect(ratio(c.borderStrong, c.surface), greaterThanOrEqualTo(3));
    });
  }
}
