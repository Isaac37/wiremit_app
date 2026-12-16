import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/services.dart';
import '../../core/format.dart';
import '../../data/wallet_repository.dart';
import '../../domain/models.dart';
import '../../shared/app_screen.dart';
import '../wallet/wallet_platform.dart';
import '../wallet/wallet_screen.dart';
import 'card_controller.dart';

/// Screen 2: card, quick actions, wallet button, card settings.
/// Provider creates the controller and disposes it when the screen closes.
class CardScreen extends StatelessWidget {
  const CardScreen(this.data, {super.key, this.isTab = false});
  final Dashboard data;
  final bool isTab;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => CardController(context.services),
        child: _CardView(data, isTab),
      );
}

class _CardView extends StatelessWidget {
  const _CardView(this.data, this.isTab);
  final Dashboard data;
  final bool isTab;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CardController>();
    final inWallet = context.watch<WalletRepository>().inWallet;
    final card = data.card;
    final wallet = walletFor(context);
    final shown = c.secrets != null;
    return AppScreen(
      title: 'Your card',
      onBack: isTab ? null : () => context.back(),
      children: [
        WmPaymentCard(
          number: shown ? Format.pan(c.secrets!.pan) : Format.maskedPan(card.last4),
          holder: card.holder,
          expiry: Format.expiry(card.month, card.year),
          cvv: c.secrets?.cvv,
          footer: shown ? 'Hiding in ${Format.countdown(Duration(seconds: c.secondsLeft))}' : null,
          spoken: shown ? null : '${card.name} ending ${card.last4.split('').join(' ')}',
        ),
        if (c.message != null) ...[const Gap(WmSpace.sm), WmNotice(c.message!, icon: Icons.lock_outline)],
        const Gap(WmSpace.lg),
        Row(children: [
          _QuickAction(Icons.ac_unit, c.frozen ? 'Unfreeze' : 'Freeze', () => c.toggle(freeze: !c.frozen)),
          _QuickAction(shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              shown ? 'Hide details' : 'Show details', c.frozen || c.busy ? null : c.toggleReveal),
          _QuickAction(Icons.tune, 'Limits', () => ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Changing limits is coming soon.')))),
        ]),
        const Gap(WmSpace.lg),
        if (inWallet)
          WmNotice(wallet.inWallet, icon: Icons.check_circle_outline, tone: context.colors.success)
        else
          WmWalletButton(wallet, onPressed: c.frozen ? null : () => context.open(WalletScreen(data, wallet))),
        const Gap(WmSpace.lg),
        Text('CARD', style: context.text.caption.copyWith(letterSpacing: 1.2)),
        WmListRow(title: 'Status', trailing: WmStatusChip(c.frozen ? WmStatus.pending : WmStatus.active,
            label: c.frozen ? 'Frozen' : null)),
        WmListRow(title: 'Contactless payments', trailing: Switch(value: c.contactless,
            onChanged: c.frozen ? null : (v) => c.toggle(tap: v))),
        WmListRow(title: 'Online payments', trailing: Switch(value: c.online,
            onChanged: c.frozen ? null : (v) => c.toggle(web: v))),
      ],
    );
  }
}

/// Round quick action with a caption.
class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          IconButton.filledTonal(onPressed: onTap, icon: Icon(icon), tooltip: label,
              style: IconButton.styleFrom(minimumSize: const Size(52, 52))),
          Text(label, style: context.text.caption, textAlign: TextAlign.center),
        ]),
      );
}
