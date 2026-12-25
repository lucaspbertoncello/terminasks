import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The focus around the panel of the notes: while it has the focus, itself or
/// something inside of it, the keys are of the panel and not of the board.
///
/// It only takes the focus itself for as long as a place that is not on the
/// screen yet is awaited.
final Provider<FocusNode> notesPanelFocusProvider = Provider((ref) {
  final node = FocusNode(debugLabel: 'notesPanel', skipTraversal: true);
  ref.onDispose(node.dispose);
  return node;
});
