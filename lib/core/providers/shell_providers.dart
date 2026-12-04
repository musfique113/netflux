import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShellNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void goTo(int index) {
    state = index;
  }
}

final NotifierProvider<ShellNavNotifier, int> shellNavProvider =
    NotifierProvider<ShellNavNotifier, int>(ShellNavNotifier.new);
