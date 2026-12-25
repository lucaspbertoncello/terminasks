import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';

/// The focus of the card of a task, by its id, for who takes the person there.
///
/// It goes away with the card. The node of a task that is not on screen has no
/// parent, and must not be asked for the focus.
final cardFocusProvider = Provider.autoDispose.family<CardFocusNode, String>((
  ref,
  id,
) {
  final node = CardFocusNode(debugLabel: 'card:$id');
  ref.onDispose(node.dispose);
  return node;
});
