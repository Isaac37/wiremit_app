import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/services.dart';
import 'document_screen.dart';
import 'identity_controller.dart';

/// Start of flow B. Provider owns the [IdentityController] for exactly as
/// long as this route lives, so leaving the flow any way at all disposes
/// it, which deletes the encrypted photos.
class IdentityFlow extends StatelessWidget {
  const IdentityFlow({super.key});
  static const route = 'identity';

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => IdentityController(context.services),
        child: const DocumentScreen(),
      );
}

/// Later steps are new routes, outside this widget; hand them the same
/// controller (without taking ownership, so it is not disposed twice).
Widget withFlow(IdentityController flow, Widget screen) => ChangeNotifierProvider.value(value: flow, child: screen);
