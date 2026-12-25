import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The focus of the button of a new task, for the form to give it back.
final Provider<FocusNode> newTaskFocusProvider = Provider((ref) {
  final node = FocusNode(debugLabel: 'newTask');
  ref.onDispose(node.dispose);
  return node;
});
