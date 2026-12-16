import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../core/settings.dart';
import '../features/home/home_shell.dart';
import 'privacy_shield.dart';
import 'services.dart';
import 'theme.dart';

class WiremitApp extends StatelessWidget {
  const WiremitApp(this.services, {super.key});
  final Services services;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: services),
      ChangeNotifierProvider.value(value: services.settings),
      ChangeNotifierProvider.value(value: services.debug),
      ChangeNotifierProvider.value(value: services.wallet),
      ChangeNotifierProvider.value(value: services.identity),
    ],
    child: Builder(
      builder: (context) {
        final mode = context.watch<Settings>().theme;
        return MaterialApp(
          title: 'Wiremit',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: buildTheme(WmColors.light, Brightness.light),
          darkTheme: buildTheme(WmColors.dark, Brightness.dark),
          builder: (context, child) {
            final dark = Theme.of(context).brightness == Brightness.dark;
            return WmTheme(
              colors: dark ? WmColors.dark : WmColors.light,
              child: PrivacyShield(child: child!),
            );
          },
          home: const HomeShell(),
        );
      },
    ),
  );
}
