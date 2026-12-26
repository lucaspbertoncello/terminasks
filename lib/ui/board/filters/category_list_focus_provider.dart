import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The focus of the first line of the list of the categories, for the key that
/// takes the person there.
final Provider<FocusNode> categoryListFocusProvider = Provider((ref) {
  final node = FocusNode(debugLabel: 'category list');
  ref.onDispose(node.dispose);
  return node;
});
