import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../data/identity_repository.dart';
import '../../data/wallet_repository.dart';
import '../../shared/app_screen.dart';
import '../../shared/state_views.dart';
import '../activity/activity_tile.dart';
import '../wallet/wallet_platform.dart';
import 'dashboard_controller.dart';
import 'dashboard_parts.dart';

/// Screen 1.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onCard, required this.onActivity, required this.onVerify, required this.onProfile});

  final VoidCallback onCard, onActivity, onVerify, onProfile;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: c.refresh,
        child: ListView(
          padding: const EdgeInsets.all(WmSpace.screen),
          children: [
            Greeting(c.data?.customer, onProfile: onProfile),
            const Gap(WmSpace.lg),
            ...switch (c.state) {
              LoadState.loading => _loading,
              LoadState.error => [ErrorView(onRetry: c.load)],
              LoadState.ready => _content(context, c),
            },
          ],
        ),
      ),
    );
  }

  static const _loading = <Widget>[
    WmSkeleton(height: 132),
    Gap(WmSpace.md),
    WmSkeleton(height: 56),
    Gap(WmSpace.lg),
    WmSkeleton(height: 68),
    Gap(WmSpace.lg),
    ActivitySkeleton(),
    ActivitySkeleton(),
    ActivitySkeleton(),
  ];

  List<Widget> _content(BuildContext context, DashboardController c) {
    final d = c.data!;
    final wallet = walletFor(context);
    final settings = context.watch<Settings>();
    final inWallet = context.watch<WalletRepository>().inWallet;
    return [
      if (c.refreshFailed) ...[
        WmNotice("Couldn't refresh. Showing your last update.", icon: Icons.cloud_off, tone: context.colors.warning),
        const Gap(WmSpace.md),
      ],
      BalanceCard(
        balance: d.balance,
        updated: Format.updatedAgo(d.updatedAt, DateTime.now()),
        hidden: settings.balanceHidden,
        onToggle: settings.toggleBalance,
      ),
      const Gap(WmSpace.md),
      IdentityBanner(context.watch<IdentityRepository>().status, onStart: onVerify),
      const Gap(WmSpace.lg),
      WmSectionHeader('Your card', action: 'Manage', onAction: onCard),
      WmCardTile(
        title: d.card.name,
        number: Format.shortPan(d.card.last4),
        status: inWallet ? wallet.inWallet : 'Not in wallet',
        active: inWallet,
        onTap: onCard,
      ),
      const Gap(WmSpace.lg),
      WmSectionHeader('Recent activity', action: 'See all', onAction: onActivity),
      if (c.rows.isEmpty) const EmptyView('No activity yet.'),
      for (final row in c.rows.take(3)) ActivityTile(row),
    ];
  }
}
