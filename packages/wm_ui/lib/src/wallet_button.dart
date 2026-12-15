import 'package:material_ui/material_ui.dart';

import 'dimens.dart';
import 'pressable.dart';
import 'theme.dart';

enum WmWallet { apple, google }

extension WmWalletText on WmWallet {
  /// Exact wording from Apple's and Google's button guidelines.
  String get addLabel =>
      this == WmWallet.apple ? 'Add to Apple Wallet' : 'Add to Google Wallet';
  String get walletName =>
      this == WmWallet.apple ? 'Apple Wallet' : 'Google Wallet';
  String get inWallet => 'In $walletName';
}

/// Black button, white text, wallet mark, as both guidelines require.
/// A hairline outline keeps its edge on dark backgrounds. The official
/// badge artwork should replace the neutral glyph in production.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton(this.wallet, {super.key, required this.onPressed});

  final WmWallet wallet;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = wallet == WmWallet.apple
        ? const BorderRadius.all(Radius.circular(10))
        : WmRadius.pill;
    return Pressable(
      onTap: onPressed,
      label: wallet.addLabel,
      builder: (pressed) => AnimatedOpacity(
        duration: WmMotion.of(context),
        opacity: onPressed == null ? 0.5 : (pressed ? 0.8 : 1),
        child: Container(
          constraints: const BoxConstraints(minHeight: WmSize.button),
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpace.lg,
            vertical: WmSpace.sm,
          ),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: radius,
            border: Border.all(
              color: dark ? const Color(0xFFA6A6A6) : Colors.black,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
              ),
              const SizedBox(width: WmSpace.sm),
              Flexible(
                child: Text(
                  wallet.addLabel,
                  style: context.text.button.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
