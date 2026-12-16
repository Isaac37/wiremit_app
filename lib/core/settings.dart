import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'storage.dart';

/// User preferences that survive a restart.
class Settings extends ChangeNotifier {
  Settings(this._store);

  final Store _store;

  ThemeMode theme = ThemeMode.system;
  bool balanceHidden = false;

  Future<void> load() async {
    final t = await _store.read(Keys.theme);
    theme = ThemeMode.values.firstWhere(
      (m) => m.name == t,
      orElse: () => ThemeMode.system,
    );
    balanceHidden = await _store.read(Keys.balanceHidden) == 'true';
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    theme = m;
    notifyListeners();
    _store.write(Keys.theme, m.name);
  }

  void toggleBalance() {
    balanceHidden = !balanceHidden;
    notifyListeners();
    _store.write(Keys.balanceHidden, '$balanceHidden');
  }
}
