import 'package:flutter/foundation.dart';

/// Lets deep-linked screens (e.g. customer calendar) switch the bottom tab.
class AppShellController extends ChangeNotifier {
  int? _pendingTabIndex;

  void requestTab(int index) {
    _pendingTabIndex = index;
    notifyListeners();
  }

  /// Returns pending tab index if any, then clears it.
  int? takePendingTabIndex() {
    final p = _pendingTabIndex;
    _pendingTabIndex = null;
    return p;
  }
}
