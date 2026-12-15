import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'dimens.dart';
import 'theme.dart';

/// Back (or close) button and a title.
class WmTopBar extends StatelessWidget {
  const WmTopBar(this.title, {super.key, this.onBack, this.onClose});

  final String title;
  final VoidCallback? onBack, onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(WmSpace.xs),
    child: Row(
      children: [
        if (onBack != null)
          WmIconButton(Icons.arrow_back, label: 'Back', onPressed: onBack)
        else
          const SizedBox(width: WmSpace.sm),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.title),
          ),
        ),
        if (onClose != null)
          WmIconButton(Icons.close, label: 'Close', onPressed: onClose),
      ],
    ),
  );
}

/// Home / Cards / Activity / Profile.
class WmBottomNav extends StatelessWidget {
  const WmBottomNav({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const _tabs = [
    (Icons.home_outlined, 'Home'),
    (Icons.credit_card_outlined, 'Cards'),
    (Icons.receipt_long_outlined, 'Activity'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: onSelect,
      backgroundColor: c.surface,
      indicatorColor: c.tint(c.primary),
      destinations: [
        for (final (icon, label) in _tabs)
          NavigationDestination(icon: Icon(icon), label: label),
      ],
    );
  }
}
