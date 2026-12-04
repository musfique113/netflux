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

class MyListNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String titleId) {
    final Set<String> next = Set<String>.of(state);
    if (next.contains(titleId)) {
      next.remove(titleId);
    } else {
      next.add(titleId);
    }
    state = next;
  }

  bool contains(String titleId) => state.contains(titleId);
}

final NotifierProvider<MyListNotifier, Set<String>> myListProvider =
    NotifierProvider<MyListNotifier, Set<String>>(MyListNotifier.new);
