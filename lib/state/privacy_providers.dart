import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kHideBalanceKey = 'balance.hidden';

class BalanceVisibilityNotifier extends Notifier<bool> {
  bool _touched = false;

  @override
  bool build() {
    _restore();
    return false;
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool hidden = prefs.getBool(kHideBalanceKey) ?? false;
    if (!_touched) {
      state = hidden;
    }
  }

  Future<void> toggle() async {
    _touched = true;
    state = !state;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHideBalanceKey, state);
  }
}

final NotifierProvider<BalanceVisibilityNotifier, bool>
    balanceVisibilityProvider =
    NotifierProvider<BalanceVisibilityNotifier, bool>(
        BalanceVisibilityNotifier.new);
