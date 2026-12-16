import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../core/settings.dart';
import '../../data/identity_repository.dart';
import '../../data/wallet_repository.dart';
import '../../domain/models.dart';
import '../../shared/app_screen.dart';
import '../dashboard/dashboard_controller.dart';
import '../gallery/gallery_screen.dart';
import 'debug_panel.dart';

/// Theme, privacy, verification status, debug switches, component gallery.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onVerify});
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DashboardController>().data;
    final settings = context.watch<Settings>();
    final identity = context.watch<IdentityRepository>().status;
    final inWallet = context.watch<WalletRepository>().inWallet;
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(WmSpace.screen), children: [
          Text(data?.customer.fullName ?? 'Profile', style: context.text.title),
          const Gap(WmSpace.lg),
          Text('Appearance', style: context.text.heading),
          const Gap(WmSpace.xs),
          WmSegmented<ThemeMode>(
            options: const {ThemeMode.system: 'System', ThemeMode.light: 'Light', ThemeMode.dark: 'Dark'},
            value: settings.theme,
            onChanged: settings.setTheme,
          ),
          WmListRow(
            title: 'Hide balance',
            trailing: Switch(value: settings.balanceHidden, onChanged: (_) => settings.toggleBalance()),
          ),
          WmListRow(
            title: 'Identity',
            subtitle: switch (identity) {
              IdentityStatus.notStarted => 'Not started',
              IdentityStatus.inReview => 'In review',
              IdentityStatus.verified => 'Verified',
            },
            trailing: identity == IdentityStatus.notStarted ? WmButton.text('Start', onPressed: onVerify) : null,
          ),
          WmListRow(
            title: 'Wallet',
            subtitle: inWallet ? 'Card added' : 'Card not added',
          ),
          WmListRow(
            title: 'Component gallery',
            subtitle: 'Every component, light and dark',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.open(const GalleryScreen()),
          ),
          if (!kReleaseMode) ...[const Gap(WmSpace.lg), const DebugPanel()],
        ]),
    );
  }
}
