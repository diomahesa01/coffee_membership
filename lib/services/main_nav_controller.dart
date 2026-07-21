/// Controller ringan untuk berpindah tab di [MainNavigationScreen].
class MainNavController {
  static void Function(int index)? _switchTab;

  static void register(void Function(int index) switchTab) {
    _switchTab = switchTab;
  }

  static void unregister() {
    _switchTab = null;
  }

  static void goToTab(int index) {
    _switchTab?.call(index);
  }

  /// Index tab Riwayat Pesanan di bottom navbar.
  static const int riwayatTabIndex = 1;
}
