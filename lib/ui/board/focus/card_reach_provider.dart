import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';

/// What a card may take by itself, as one that lands or that takes the place of
/// another, without getting in the way of the person.
enum CardReach {
  /// Nothing: something is open over the board, or the person is writing.
  nothing,

  /// The selection alone: the person is in the panel of the notes.
  selection,

  /// The selection and the focus.
  focus,
}

/// Tells what a card may take at the moment it is asked.
final Provider<CardReach Function()> cardReachProvider = Provider((ref) {
  return () {
    if (ref.read(openLayerProvider) != null) {
      return CardReach.nothing;
    }
    if (ref.read(notesPanelFocusProvider).hasFocus) {
      return CardReach.selection;
    }
    return isWriting() ? CardReach.nothing : CardReach.focus;
  };
});
