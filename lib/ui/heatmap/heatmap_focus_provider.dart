import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The focus of the days of the heatmap, which are one stop of the keyboard.
final Provider<FocusNode> heatmapFocusProvider = Provider((ref) {
  final node = FocusNode(debugLabel: 'heatmap');
  ref.onDispose(node.dispose);
  return node;
});
