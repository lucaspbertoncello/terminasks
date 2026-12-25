import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The focus of the date of the board, for the calendar to give it back.
final Provider<FocusNode> dateFocusProvider = Provider((ref) {
  final node = FocusNode(debugLabel: 'date');
  ref.onDispose(node.dispose);
  return node;
});
