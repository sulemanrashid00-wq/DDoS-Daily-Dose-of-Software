import 'package:flutter/foundation.dart';

/// Global tab-switch bus: lets the drawer (or any screen) switch the shell's
/// active tab without replacing the navigation stack. Consumed by
/// [BottomNavShell]; the drawer calls [TabSwitchNotifier.goTo].
class TabSwitchNotifier extends ChangeNotifier {
  int _index = 0;

  int get index => _index;

  void goTo(int index) {
    if (_index == index) return;
    _index = index;
    notifyListeners();
  }
}

/// Global instance consumed by [BottomNavShell] and the drawer.
final TabSwitchNotifier tabSwitch = TabSwitchNotifier();

