import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/services.dart';
import '../activity/activity_screen.dart';
import '../card/card_screen.dart';
import '../dashboard/dashboard_controller.dart';
import '../dashboard/dashboard_screen.dart';
import '../identity/identity_flow.dart';
import '../profile/profile_screen.dart';

/// Provides the dashboard data to every tab, so they share one load.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => DashboardController(context.services.dashboard),
        child: const _Tabs(),
      );
}

class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  int tab = 0;

  void _go(int i) => setState(() => tab = i);

  void _card() {
    final data = context.read<DashboardController>().data;
    if (data != null) context.open(CardScreen(data));
  }

  void _verify() => context.open(const IdentityFlow(), name: IdentityFlow.route);

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DashboardController>().data;
    return Scaffold(
      body: switch (tab) {
        0 => DashboardScreen(onCard: _card, onActivity: () => _go(2), onVerify: _verify, onProfile: () => _go(3)),
        1 => data == null ? const Center(child: WmSkeleton(width: 280, height: 180)) : CardScreen(data, isTab: true),
        2 => const ActivityScreen(),
        _ => ProfileScreen(onVerify: _verify),
      },
      bottomNavigationBar: WmBottomNav(index: tab, onSelect: _go),
    );
  }
}
