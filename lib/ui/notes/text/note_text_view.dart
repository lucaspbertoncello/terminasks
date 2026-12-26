import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/links/link_menu_area.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/text/note_text_area.dart';
import 'package:terminasks/ui/notes/text/note_text_controller.dart';
import 'package:terminasks/ui/notes/text/note_text_frame.dart';
import 'package:terminasks/ui/notes/text/note_text_links.dart';
import 'package:terminasks/ui/notes/text/note_text_saver.dart';
import 'package:terminasks/ui/notes/text/note_unread.dart';
import 'package:terminasks/ui/notes/text/turn_note_box.dart';

/// The text of an open note, read or written. It comes from the database once,
/// and from then on it is here: what changes it is saved in a while.
///
/// Nothing is written while the text has not come, nor when it could not be
/// read.
class NoteTextView extends ConsumerStatefulWidget {
  /// Creates the text of the note [noteId], as large as its room. Another note
  /// needs another key.
  const NoteTextView({required this.noteId, super.key});

  /// The open note.
  final String noteId;

  @override
  ConsumerState<NoteTextView> createState() => NoteTextViewState();
}

/// The text of an open note, for who takes the person to read it or to write
/// it. Only here it goes from one to the other.
class NoteTextViewState extends ConsumerState<NoteTextView> {
  final ScrollController _scroll = ScrollController();

  // It cannot be taken while the note is read.
  final FocusNode _fieldFocus = FocusNode(canRequestFocus: false);

  // Null until the text comes.
  NoteTextController? _text;

  late final NoteTextSaver _saver = NoteTextSaver(ref, widget.noteId);
  late final NoteTextLinks _links = NoteTextLinks(ref);

  bool _isWriting = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      noteTextProvider(widget.noteId),
      fireImmediately: true,
      (_, text) => _receive(text.value),
    );
  }

  @override
  void deactivate() {
    // Otherwise Flutter gives the focus to who had it before, and a card that
    // gets it is selected.
    _fieldFocus.unfocus();
    super.deactivate();
  }

  @override
  void dispose() {
    _text?.dispose();
    _fieldFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Whether the text came and has nothing written in it.
  bool get isBlank => _text?.body.trim().isEmpty ?? false;

  /// Goes to the reading, with the focus.
  void read() {
    _stopWriting();
    NotesFocus.maybeOf(context)?.give(openNotePlace);
  }

  /// Goes to the writing, with the focus and with the caret at the end of the
  /// line number [line], from 0; without it, at the end of the text.
  void write({int? line}) {
    final text = _text;
    if (text == null) {
      return;
    }
    text.placeCaret(line: line);
    _startWriting();
    _fieldFocus.requestFocus();
  }

  /// Goes to the writing with the address of the link number [link], from 0,
  /// out into sight and selected, to be changed.
  void editLink(int link) {
    if (_text != null) {
      _startWriting();
      _fieldFocus.requestFocus();
      _links.edit(link);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = ref.watch(
      noteTextProvider(widget.noteId).select((text) => text.hasError),
    );
    return LinkMenuArea(
      key: _links.menuKey,
      scroll: _scroll,
      onEdit: editLink,
      onLeave: _links.leaveMenu,
      child: NoteTextFrame(
        scroll: _scroll,
        isReading: !_isWriting,
        onFocus: _passFocus,
        onEdit: write,
        child: switch (_text) {
          final text? => NoteTextArea(
            text: text,
            scroll: _scroll,
            fieldKey: _links.fieldKey,
            fieldFocus: _fieldFocus,
            isWriting: _isWriting,
            onChanged: () => _saver.save(text.body),
            onLeave: _leave,
            onToggle: (line) => _toggle(text, line),
            onOpenLink: (link) => _links.open(text, link),
            onLinkMenu: _links.openMenu,
            onEdit: (line) => write(line: line),
            onLinkChanged: _links.tellChanged,
            onBoxTurned: () => hearBoxTurned(ref),
          ),
          null when isUnread => const NoteUnread(),
          null => const SizedBox.expand(),
        },
      ),
    );
  }

  /// Takes the text that was read, and no other after it: what is saved from
  /// here would bring the caret to another place. An empty one that the person
  /// chose is to be written.
  void _receive(String? body) {
    if (body == null || _text != null) {
      return;
    }
    final text = NoteTextController(body);
    _saver.receive(text.body);
    setState(() => _text = text);
    if (body.trim().isEmpty && ref.read(notesPanelProvider).isNoteChosen) {
      _startWriting();
      if (_isReadingFocused) {
        _passFocus();
      }
    }
  }

  void _startWriting() {
    _fieldFocus.canRequestFocus = true;
    setState(() => _isWriting = true);
  }

  void _stopWriting() {
    if (_isWriting) {
      _text?.foldAll();
      _fieldFocus.canRequestFocus = false;
      setState(() => _isWriting = false);
    }
  }

  /// Follows the person out of the field, who took the focus somewhere else or,
  /// when the field still has it, goes back to the reading.
  void _leave() {
    if (_fieldFocus.hasFocus) {
      read();
    } else if (!_isReadingFocused) {
      _stopWriting();
    }
  }

  bool get _isReadingFocused =>
      NotesFocus.maybeOf(context)?.current == openNotePlace;

  /// Who is given the text of a note that is being written is given the field.
  void _passFocus() {
    if (_isWriting) {
      _fieldFocus.requestFocus();
    }
  }

  void _toggle(NoteTextController text, int line) {
    if (turnNoteBox(ref, text, _saver, line)) {
      setState(() {});
    }
  }
}
