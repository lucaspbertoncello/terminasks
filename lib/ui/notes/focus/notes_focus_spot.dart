import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

/// Gives [place] a focus node that lives as long as it is on the screen.
///
/// The `NotesFocus` above, when there is one, gives the focus to it.
class NotesFocusSpot extends StatefulWidget {
  /// Creates the spot of [place], drawn by [builder].
  const NotesFocusSpot({required this.place, required this.builder, super.key});

  /// What takes the focus here.
  final NotesPlace place;

  /// Draws what takes the focus, with the node it is given.
  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<NotesFocusSpot> createState() => _NotesFocusSpotState();
}

class _NotesFocusSpotState extends State<NotesFocusSpot> {
  final FocusNode _node = FocusNode();
  late final NotesFocusState? _panel = NotesFocus.maybeOf(context);

  @override
  void initState() {
    super.initState();
    _panel?.enter(widget.place, _node);
  }

  @override
  void didUpdateWidget(NotesFocusSpot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place != widget.place) {
      _panel
        ?..leave(oldWidget.place, _node)
        ..enter(widget.place, _node);
    }
  }

  @override
  void deactivate() {
    // Otherwise Flutter gives the focus to who had it before, and a card that
    // gets it is selected.
    _node.unfocus();
    super.deactivate();
  }

  @override
  void dispose() {
    _panel?.leave(widget.place, _node);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);
}
