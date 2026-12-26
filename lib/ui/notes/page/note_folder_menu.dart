import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/shared/choice_list/choice_list.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The button that says the folder of the open note, and the list that hangs
/// from it, to take the note to another one.
class NoteFolderMenu extends StatefulWidget {
  /// Creates the button of a note that is in [folderId].
  const NoteFolderMenu({
    required this.folders,
    required this.folderId,
    required this.onMove,
    super.key,
  });

  /// Every folder, in the order of the screen.
  final List<NoteFolder> folders;

  /// The folder of the note; null, or one that is not there, is the root.
  final String? folderId;

  /// Hears the folder that is chosen, when it is another one. Null is the root.
  final ValueChanged<String?> onMove;

  @override
  State<NoteFolderMenu> createState() => _NoteFolderMenuState();
}

class _NoteFolderMenuState extends State<NoteFolderMenu> {
  static const double _gap = 6;

  // With the border around it.
  static const double _minWidth = 200;
  static const double _maxWidth = 360;

  static const String _root = 'raiz';

  bool _isOpen = false;

  NoteFolder? get _folder {
    return widget.folders
        .where((folder) => folder.id == widget.folderId)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final folder = _folder;
    return NotesFocusSpot(
      place: (spot: NotesSpot.folderOfNote, id: null),
      builder: (_, focus) => Popover(
        isOpen: _isOpen,
        // A press outside takes the focus to where it is.
        onClose: (reason) => reason == PopoverClose.outside
            ? setState(() => _isOpen = false)
            : _closeTo(focus),
        gap: _gap,
        alignsRight: true,
        minWidth: _minWidth,
        padding: EdgeInsets.zero,
        panelKey: const ValueKey('folders'),
        builder: (_) => ChoiceList(
          choices: [
            (value: null, folder: null, label: _root),
            for (final NoteFolder(:id, :name) in widget.folders)
              (value: id, folder: null, label: '$name/'),
          ],
          chosen: folder?.id,
          onChoose: (id) => _choose(id, focus),
          onClose: () => _closeTo(focus),
          maxWidth: metrics.snap(_maxWidth) - 2 * metrics.hairline,
        ),
        child: SmallButton(
          key: const ValueKey('folder'),
          label: 'pasta: ${folder?.name ?? _root}',
          opensList: true,
          isExpanded: _isOpen,
          focusNode: focus,
          onPressed: () =>
              _isOpen ? _closeTo(focus) : setState(() => _isOpen = true),
        ),
      ),
    );
  }

  /// Closes the list and gives the focus to the [button], first: taken off the
  /// screen with the list, it would go to who had it before.
  void _closeTo(FocusNode button) {
    button.requestFocus();
    setState(() => _isOpen = false);
  }

  void _choose(String? id, FocusNode button) {
    _closeTo(button);
    if (id != _folder?.id) {
      widget.onMove(id);
    }
  }
}
