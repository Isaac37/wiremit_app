import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/services.dart';
import '../../core/format.dart';
import '../../domain/models.dart';
import '../../shared/result_view.dart';
import 'wallet_confirm.dart';
import 'wallet_controller.dart';

/// Screen 3 and its outcomes ("Card added", failures) on one route, so
/// back is blocked while the card is being added.
class WalletScreen extends StatelessWidget {
  const WalletScreen(this.data, this.wallet, {super.key});
  final Dashboard data;
  final WmWallet wallet;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => WalletController(context.services.wallet),
        child: Consumer<WalletController>(
          builder: (context, c, _) => PopScope(
            canPop: c.step != WalletStep.adding,
            child: AnimatedSwitcher(duration: WmMotion.of(context), child: _view(context, c)),
          ),
        ),
      );

  Widget _view(BuildContext context, WalletController c) {
    final w = wallet;
    final card = data.card;
    final colors = context.colors;
    final back = WmButton('Back to card', onPressed: () => context.back());
    return switch (c.step) {
      WalletStep.added => ResultView(
          key: const ValueKey('added'),
          title: 'Card added',
          icon: Icons.check_circle_outline,
          tone: colors.success,
          heading: 'Your card is in ${w.walletName}',
          message: 'Pay in shops, apps and online wherever you see the contactless symbol.',
          extra: [WmCardTile(title: card.name, number: Format.shortPan(card.last4), status: w.inWallet, active: true)],
          actions: [WmButton('Done', onPressed: () => context.back())],
        ),
      WalletStep.notEligible => ResultView(
          key: const ValueKey('ineligible'),
          title: w.addLabel,
          icon: Icons.error_outline,
          tone: colors.error,
          heading: "This card can't be added yet",
          message: "It isn't eligible for ${w.walletName} right now, often until your identity check is done. "
              'Nothing was added and you have not been charged.',
          actions: [back, WmButton.secondary('Try again', onPressed: c.start)],
        ),
      WalletStep.tooManyTries => ResultView(
          key: const ValueKey('tries'),
          title: w.addLabel,
          icon: Icons.lock_clock_outlined,
          tone: colors.error,
          heading: 'Too many incorrect codes',
          message: 'For your security we stopped this attempt. Wait a few minutes, then try again with a new code.',
          actions: [back, WmButton.secondary('Try again', onPressed: c.start)],
        ),
      WalletStep.adding => AddingView(progress: c.progress, wallet: w),
      _ => ConfirmView(card: card, phone: data.customer.maskedPhone, wallet: w),
    };
  }
}
