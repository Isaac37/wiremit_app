import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/biometrics.dart';
import '../core/debug.dart';
import '../core/secure_files.dart';
import '../core/settings.dart';
import '../core/storage.dart';
import '../data/dashboard_repository.dart';
import '../data/identity_repository.dart';
import '../data/wallet_repository.dart';

/// Everything the app shares, built once in main() (or with fakes in tests).
class Services {
  Services({
    required this.store,
    required this.debug,
    required this.dashboard,
    required this.wallet,
    required this.identity,
  }) : settings = Settings(store),
       files = SecureFiles(store);

  factory Services.real() {
    final store = Store(), debug = Debug();
    return Services(
      store: store,
      debug: debug,
      dashboard: DashboardRepository(debug),
      wallet: WalletRepository(store, debug),
      identity: IdentityRepository(store),
    );
  }

  final Store store;
  final Debug debug;
  final Settings settings;
  final SecureFiles files;
  final DashboardRepository dashboard;
  final WalletRepository wallet;
  final IdentityRepository identity;
  final biometrics = Biometrics();

  Future<void> init() =>
      Future.wait([settings.load(), wallet.load(), identity.load()]);
}

/// `context.services`: the shared services, provided once in [WiremitApp].
/// Reading them never rebuilds a widget.
extension ServicesContext on BuildContext {
  Services get services => Provider.of<Services>(this, listen: false);
}
