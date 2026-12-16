import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../shared/app_screen.dart';

void _tap() {}

Widget _col(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final c in children) Padding(padding: const EdgeInsets.only(bottom: WmSpace.xs), child: c)],
    );

/// (title, builder) for each component; builders run inside a themed panel.
final gallerySections = <(String, WidgetBuilder)>[
  ('Buttons', (_) => _col([
        const WmButton('Primary', onPressed: _tap),
        const WmButton('Disabled', onPressed: null),
        const WmButton('Loading', onPressed: _tap, loading: true),
        const WmButton.secondary('Secondary', icon: Icons.refresh, onPressed: _tap),
        const Row(children: [WmButton.text('Text', onPressed: _tap), WmIconButton(Icons.close, label: 'Icon', onPressed: _tap)]),
      ])),
  ('Wallet buttons', (_) => _col([
        const WmWalletButton(WmWallet.apple, onPressed: _tap),
        const WmWalletButton(WmWallet.google, onPressed: _tap),
        const WmWalletButton(WmWallet.google, onPressed: null),
      ])),
  ('Amount', (_) => _col(const [
        WmAmount('USD 1,240.50'),
        WmAmount('USD 1,240.50', hidden: true),
        WmAmount('+USD 100.00', large: false),
      ])),
  ('Status chips and chips', (_) => Wrap(spacing: WmSpace.xs, runSpacing: WmSpace.xs, children: [
        for (final s in WmStatus.values) WmStatusChip(s),
        const WmChip('Outline'),
        const WmChip('Current', current: true),
        const WmChip('Done', done: true),
      ])),
  ('Card tile and card', (_) => _col(const [
        WmCardTile(title: 'Wiremit Visa', number: '•••• 4417', status: 'Not in wallet', onTap: _tap),
        WmCardTile(title: 'Wiremit Visa', number: '•••• 4417', status: 'In Apple Wallet', active: true),
        WmPaymentCard(number: '•••• •••• •••• 4417', holder: 'Rudo Moyo', expiry: '08/29'),
        WmPaymentCard(number: '4000 0000 0000 4417', holder: 'Rudo Moyo', expiry: '08/29', cvv: '382', footer: 'Hiding in 0:30'),
      ])),
  ('List row and section header', (_) => _col(const [
        WmSectionHeader('Recent activity', action: 'See all', onAction: _tap),
        WmListRow(leading: WmAvatar('TM'), title: 'Tariro M.', subtitle: 'Today, 08:12', trailing: WmStatusChip(WmStatus.pending)),
      ])),
  ('Segmented control', (_) => _col([
        WmSegmented<int>(options: const {0: 'Passport', 1: 'National ID', 2: 'Licence'}, value: 0, onChanged: (_) {}),
        const WmSegmented<int>(options: {0: 'Disabled', 1: 'Selected'}, value: 1, onChanged: null),
      ])),
  ('Code input', (_) => _col([
        WmCodeInput(controller: TextEditingController(text: '481')),
        WmCodeInput(controller: TextEditingController(text: '000000'), error: "That code didn't match."),
      ])),
  ('Camera frame', (_) => _col([
        const WmCameraFrame(child: Center(child: Text('Document'))),
        Row(children: [
          const Expanded(child: WmCameraFrame(face: true, progress: 0.4, child: SizedBox())),
          const Gap(WmSpace.md),
          Expanded(child: WmCameraFrame(face: true, progress: 1, color: WmColors.light.success, child: const SizedBox())),
        ]),
      ])),
  ('Steps, progress, notice, skeleton', (_) => _col([
        const WmStepIndicator(step: 2, label: 'Liveness'),
        const WmProgressBar(0.6),
        const WmNotice('Verify your identity to unlock your card', icon: Icons.verified_user_outlined),
        WmNotice('Identity verified', icon: Icons.check_circle_outline, tone: WmColors.light.success),
        const WmSkeleton(height: 40),
      ])),
  ('Surface, thumbnail, badge icon', (context) => _col([
        const WmSurface(child: Text('Surface')),
        const WmSurface(muted: true, child: Row(children: [WmCardThumb(), Gap(WmSpace.md), Text('Muted surface')])),
        Center(child: WmBadgeIcon(Icons.check_circle_outline, tone: context.colors.success)),
      ])),
  ('Top bar and bottom nav', (_) => _col([
        WmTopBar('Title', onBack: _tap, onClose: _tap),
        WmBottomNav(index: 0, onSelect: (_) {}),
      ])),
];
