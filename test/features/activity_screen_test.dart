import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/app/app.dart';
import 'package:wiremit_app/features/activity/activity_tile.dart';

import '../helpers.dart';

void main() {
  testWidgets('lists activity, building only the rows on screen', (t) async {
    await t.pumpWidget(WiremitApp(testServices()));
    await t.pump(loadTime);

    await t.tap(find.text('Activity')); // bottom navigation
    await t.pump(const Duration(milliseconds: 300));

    expect(find.text('Tariro M.'), findsOneWidget);
    // 1,000 items, but ListView.builder only builds what fits on screen.
    final built = find.byType(ActivityTile).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(50));
  });
}
