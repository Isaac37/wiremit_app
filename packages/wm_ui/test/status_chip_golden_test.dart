import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Tests draw text as black boxes unless a real font is loaded. The family
/// name matches TextStyle(fontFamily: 'Poppins', package: 'wm_ui').
Future<void> loadPoppins() async {
  final loader = FontLoader('packages/wm_ui/Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = File('fonts/Poppins-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

const chipsKey = ValueKey('chips');

/// Every status, on the theme's own background.
Widget allChips(WmColors colors) => WmTheme(
  colors: colors,
  child: RepaintBoundary(
    key: chipsKey,
    child: Container(
      color: colors.background,
      padding: const EdgeInsets.all(WmSpace.md),
      child: Wrap(
        spacing: WmSpace.xs,
        runSpacing: WmSpace.xs,
        children: [for (final s in WmStatus.values) WmStatusChip(s)],
      ),
    ),
  ),
);

void main() {
  setUpAll(loadPoppins);

  for (final (name, colors) in [
    ('light', WmColors.light),
    ('dark', WmColors.dark),
  ]) {
    testWidgets('status chips match the golden, $name', (t) async {
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Center(child: allChips(colors)),
        ),
      );

      await expectLater(
        find.byKey(chipsKey),
        matchesGoldenFile('goldens/status_chip_$name.png'),
      );
    });
  }
}
