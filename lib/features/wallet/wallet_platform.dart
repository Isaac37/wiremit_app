import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

/// Apple Wallet on iOS, Google Wallet everywhere else.
WmWallet walletFor(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS ? WmWallet.apple : WmWallet.google;
