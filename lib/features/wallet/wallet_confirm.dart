import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../core/format.dart';
import '../../domain/models.dart';
import '../../shared/app_screen.dart';
import 'wallet_controller.dart';
import 'wallet_terms.dart';

/// Screen 3: card summary, one-time code, terms.
class ConfirmView extends StatelessWidget {
  const ConfirmView({super.key, required this.card, required this.phone, required this.wallet});

  final PaymentCard card;
  final String phone;
  final WmWallet wallet;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WalletController>();
    final t = context.text;
    final busy = c.step == WalletStep.verifying;
    return AppScreen(
      title: wallet.addLabel,
      onBack: () => context.back(),
      actions: [
        WmButton('Verify and add card', loading: busy, onPressed: c.canSubmit ? c.submit : null),
        Center(child: WmButton.text('Cancel', onPressed: busy ? null : () => context.back())),
      ],
      children: [
        WmSurface(
          muted: true,
          child: Row(children: [
            const WmCardThumb(),
            const Gap(WmSpace.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${card.name} ${Format.shortPan(card.last4)}', style: t.body),
                Text('${card.holder} · Expires ${Format.expiry(card.month, card.year)}', style: t.caption),
              ]),
            ),
          ]),
        ),
        const Gap(WmSpace.lg),
        Semantics(header: true, child: Text("Confirm it's you", style: t.title)),
        if (c.step == WalletStep.checking) ...[
          const Gap(WmSpace.md),
          const WmSkeleton(height: 56),
        ] else ...[
          Text('We sent a 6-digit code to $phone.', style: t.caption),
          const Gap(WmSpace.lg),
          WmCodeInput(controller: c.code, error: c.error, enabled: !busy, autofocus: true),
          Center(
            child: c.resendIn > 0
                ? Padding(
                    padding: const EdgeInsets.all(WmSpace.sm),
                    child: Text('Resend code in ${Format.countdown(Duration(seconds: c.resendIn))}',
                        style: t.caption.copyWith(fontFeatures: WmText.tabular)),
                  )
                : WmButton.text('Resend code', onPressed: c.sendCode),
          ),
          CheckboxListTile(
            value: c.terms,
            onChanged: busy ? null : (v) => c.setTerms(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text('I agree to the card terms for digital wallets', style: t.body),
            subtitle: Text('${wallet.walletName} gets a secure token, never your card number.', style: t.caption),
          ),
          Align(alignment: Alignment.centerLeft, child: WmButton.text('Read the terms', onPressed: () => showWalletTerms(context))),
        ],
      ],
    );
  }
}

/// "Adding your card…" with progress.
class AddingView extends StatelessWidget {
  const AddingView({super.key, required this.progress, required this.wallet});
  final double progress;
  final WmWallet wallet;

  @override
  Widget build(BuildContext context) => AppScreen(title: 'Adding your card', children: [
        const Gap(WmSpace.xl),
        WmProgressBar(progress),
        const Gap(WmSpace.md),
        Semantics(
          liveRegion: true,
          child: Text('Talking to ${wallet.walletName}… keep Wiremit open.', style: context.text.body),
        ),
      ]);
}
