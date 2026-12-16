import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/format.dart';
import '../../domain/models.dart';
import '../../shared/app_screen.dart';

/// Avatar, greeting and first name.
class Greeting extends StatelessWidget {
  const Greeting(this.customer, {super.key, required this.onProfile});
  final Customer? customer;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) => Row(children: [
        WmAvatar(customer == null ? '' : Format.initials(customer!.fullName)),
        const Gap(WmSpace.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Format.greeting(DateTime.now()), style: context.text.caption),
            Text(customer?.firstName ?? '', style: context.text.heading),
          ]),
        ),
        WmIconButton(Icons.settings_outlined, label: 'Profile and settings', onPressed: onProfile),
      ]);
}

/// The one bold element on the screen: balance on the brand colour.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance, required this.updated, required this.hidden, required this.onToggle});
  final Money balance;
  final String updated;
  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final on = context.text.caption.copyWith(color: c.onPrimary);
    return Container(
      padding: const EdgeInsets.fromLTRB(WmSpace.lg, WmSpace.sm, WmSpace.xs, WmSpace.lg),
      decoration: BoxDecoration(color: c.primary, borderRadius: WmRadius.card),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Available balance', style: on)),
          IconButton(
            tooltip: hidden ? 'Show balance' : 'Hide balance',
            onPressed: onToggle,
            icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: c.onPrimary),
          ),
        ]),
        WmAmount(Format.money(balance), spoken: 'Available balance, ${Format.moneySpoken(balance)}', hidden: hidden, color: c.onPrimary),
        const Gap(WmSpace.xxs),
        Text(updated, style: on),
      ]),
    );
  }
}

/// Identity status: not started (call to action), in review, verified.
class IdentityBanner extends StatelessWidget {
  const IdentityBanner(this.status, {super.key, required this.onStart});
  final IdentityStatus status;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => switch (status) {
        IdentityStatus.notStarted => WmNotice('Verify your identity to unlock your card',
            icon: Icons.verified_user_outlined, action: WmButton.text('Start', onPressed: onStart)),
        IdentityStatus.inReview => WmNotice('We usually finish within a few minutes.',
            title: 'Identity check in review', icon: Icons.schedule, tone: context.colors.warning),
        IdentityStatus.verified => WmNotice('Your card is fully unlocked.',
            title: 'Identity verified', icon: Icons.verified_outlined, tone: context.colors.success),
      };
}
