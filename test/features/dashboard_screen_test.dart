import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/app/app.dart';
import 'package:wm_ui/wm_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('shows skeletons, then the balance and latest activity', (
    t,
  ) async {
    await t.pumpWidget(WiremitApp(testServices()));

    expect(find.byType(WmSkeleton), findsWidgets);
    expect(find.text('USD 1,240.50'), findsNothing);

    await t.pump(loadTime);

    await t.scrollUntilVisible(
      find.text('Tariro M.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.byType(WmSkeleton), findsNothing);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
  });

  testWidgets('hides the balance and remembers the choice', (t) async {
    final services = testServices();
    await t.pumpWidget(WiremitApp(services));
    await t.pump(loadTime);

    await t.tap(find.byTooltip('Hide balance'));
    await t.pump(); // starts the cross-fade
    await t.pump(const Duration(milliseconds: 300));

    expect(find.text('USD 1,240.50'), findsNothing);
    expect(find.text('USD ••••••'), findsOneWidget);
    expect(services.settings.balanceHidden, isTrue);
  });

  testWidgets('shows an error with retry when loading fails', (t) async {
    final services = testServices(failDashboard: true);
    await t.pumpWidget(WiremitApp(services));
    await t.pump(loadTime);

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsNothing);

    // The "network" recovers, and the customer taps Try again.
    services.debug.failDashboard = false;
    await t.tap(find.text('Try again'));
    await t.pump(loadTime);

    expect(find.text('Something went wrong'), findsNothing);
    expect(find.text('USD 1,240.50'), findsOneWidget);
  });
}
