import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ShellNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void goTo(int index) {
    state = index;
  }
}

final NotifierProvider<ShellNavNotifier, int> shellNavProvider =
    NotifierProvider<ShellNavNotifier, int>(ShellNavNotifier.new);

final Provider<FocusNode> searchFieldFocusProvider = Provider<FocusNode>((
  Ref ref,
) {
  final FocusNode node = FocusNode();
  ref.onDispose(node.dispose);
  return node;
});
