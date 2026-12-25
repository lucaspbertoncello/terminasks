import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';

/// Knows who can take the focus in the panel of the notes now. Without one
/// above, a `NotesFocusSpot` only builds its child.
class NotesFocus extends ConsumerStatefulWidget {
  /// Creates it around the panel, which is [child].
  const NotesFocus({required this.child, super.key});

  /// The panel, on the screen or not.
  final Widget child;

  /// Who gives the focus around [context], or null out of the panel.
  static NotesFocusState? maybeOf(BuildContext context) {
    return context.findAncestorStateOfType<NotesFocusState>();
  }

  @override
  ConsumerState<NotesFocus> createState() => NotesFocusState();
}

/// Gives the focus to the places of the panel.
class NotesFocusState extends ConsumerState<NotesFocus> {
  late final FocusNode _panel = ref.read(notesPanelFocusProvider);
  final Map<NotesPlace, FocusNode> _nodes = {};
  final ValueNotifier<NotesPlace?> _awaited = ValueNotifier(null);

  // The last place that was asked for, until the focus goes to another.
  NotesPlace? _given;

  /// The place that was asked for and is not on the screen yet.
  ValueListenable<NotesPlace?> get awaited => _awaited;

  /// The place that has the focus, or null when it is in none.
  NotesPlace? get current {
    return _nodes.entries
        .where((entry) => entry.value.hasPrimaryFocus)
        .firstOrNull
        ?.key;
  }

  /// Whether what has the focus was given it, and not reached with a key or
  /// with the mouse.
  bool get isGiven => _given != null && _given == current;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_follow);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_follow);
    _awaited.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      // As with a button: a click anywhere else takes the focus away.
      onTapInside: (_) => forget(),
      onTapOutside: (_) => forget(),
      child: Focus(
        focusNode: _panel,
        skipTraversal: true,
        includeSemantics: false,
        child: widget.child,
      ),
    );
  }

  /// Gives the focus to [place], in the place of who was asked for before. One
  /// that is not on the screen gets it as it appears, unless the focus goes
  /// elsewhere first; until then the panel itself holds it.
  void give(NotesPlace place) {
    _given = place;
    final node = _nodes[place];
    _awaited.value = node == null ? place : null;
    (node ?? _panel).requestFocus();
  }

  /// Takes [node] as the focus of [place], which is now on the screen.
  void enter(NotesPlace place, FocusNode node) {
    _nodes[place] = node;
    if (_awaited.value == place) {
      node.requestFocus();
    }
  }

  /// Takes the focus [node] of [place] as gone from the screen.
  void leave(NotesPlace place, FocusNode node) {
    // Another one may have taken the place already.
    if (_nodes[place] == node) {
      _nodes.remove(place);
    }
  }

  /// Leaves nobody awaited, and lets the focus of the panel itself go.
  void forget() {
    if (_awaited.value != null) {
      _awaited.value = null;
      _panel.unfocus();
    }
  }

  void _follow() {
    if (_panel.hasPrimaryFocus) {
      return;
    }
    // The awaited place got the focus, or somebody else did.
    _awaited.value = null;
    if (!isGiven) {
      _given = null;
    }
  }
}
