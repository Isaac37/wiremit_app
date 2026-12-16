import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Card terms for digital wallets (sample text).
void showWalletTerms(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.lg),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Card terms for digital wallets', style: context.text.title),
            for (final line in const [
              'Your card number is never stored on your phone; the wallet keeps a device-only token.',
              'Wallet payments have the same limits and protection as your card.',
              'Freeze your card in Wiremit and the wallet token stops working at once.',
            ])
              Padding(padding: const EdgeInsets.only(top: WmSpace.sm), child: Text('•  $line', style: context.text.body)),
          ]),
        ),
      ),
    );
