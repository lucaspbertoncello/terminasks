import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_choices.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/ui/board/form/fields/note_row_words.dart';
import 'package:terminasks/ui/board/form/pickers/note_picker.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of the note of the task: `nota:`, the button that opens the list of
/// notes and, after it, what goes with the note that is chosen.
class NoteFieldRow extends StatefulWidget {
  /// Creates the line of [note], over the notes of [book].
  const NoteFieldRow({
    required this.note,
    required this.book,
    required this.isOpen,
    required this.onShow,
    required this.onChoose,
    required this.onCreate,
    required this.onOpenNote,
    super.key,
  });

  /// The note of the form; null when the task has none.
  final ChosenNote? note;

  /// The folders and the notes, as far as they were read.
  final AsyncValue<NoteBook> book;

  /// Whether the list is open.
  final bool isOpen;

  /// Asks for the list to be open, or to close.
  final void Function({required bool isOpen}) onShow;

  /// Hears the id of the note that is chosen, or null for none.
  final ValueChanged<String?> onChoose;

  /// Hears the asking for a new note.
  final VoidCallback onCreate;

  /// What `abrir a nota` does.
  final VoidCallback onOpenNote;

  @override
  State<NoteFieldRow> createState() => _NoteFieldRowState();
}

class _NoteFieldRowState extends State<NoteFieldRow> {
  static const double _gap = 8;
  static const double _listMinWidth = 280;
  static const double _listGap = 6;
  static const String _label = 'nota:';
  static const String _hint = 'para quando a descrição não basta';

  final FocusNode _button = FocusNode();

  @override
  void dispose() {
    _button.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    final book = widget.book;
    final read = book.hasError ? null : book.value;
    // With its height already said, the body measures itself without asking
    // the builder, which cannot answer.
    return SizedBox(
      height: metrics.snap(SmallButton.fieldHeight),
      child: LayoutBuilder(
        builder: (_, room) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const NoteRowWords(_label, key: ValueKey('noteLabel')),
            gap,
            if (book.hasError)
              const Flexible(child: NoteRowWords(notesReadFailureText))
            else if (read != null)
              ..._choice(read, gap, room.maxWidth),
          ],
        ),
      ),
    );
  }

  /// The button of the list and what comes after it, in a line [width] wide.
  List<Widget> _choice(NoteBook book, Widget gap, double width) {
    final note = noteIn(book, widget.note);
    final isNew = note?.isNew ?? false;
    final found = note == null || isNew ? null : book.find(note.id);
    final title = isNew ? 'será criada ao salvar' : found?.title ?? noNoteName;
    final button = _picking(
      book,
      width,
      SmallButton(
        key: const ValueKey('noteField'),
        label: title,
        semanticLabel: 'Nota: $title',
        kind: SmallButtonKind.field,
        isChosen: isNew || found != null,
        opensList: true,
        isExpanded: widget.isOpen,
        focusNode: _button,
        onPressed: () => widget.onShow(isOpen: !widget.isOpen),
      ),
    );
    // A title gives way to what comes after it; `nenhuma` is short, and there
    // the hint does.
    final hasHint = found == null && !isNew;
    return [
      if (hasHint) button else Flexible(child: button),
      if (found != null) ...[
        gap,
        SmallButton(
          key: const ValueKey('openNote'),
          label: 'abrir a nota',
          kind: SmallButtonKind.field,
          onPressed: widget.onOpenNote,
        ),
      ] else if (hasHint) ...[
        gap,
        const Flexible(child: NoteRowWords(_hint, key: ValueKey('noteHint'))),
      ],
    ];
  }

  /// [button] with the list of notes hanging from it, in a line [width] wide.
  Widget _picking(NoteBook book, double width, Widget button) {
    return Popover(
      isOpen: widget.isOpen,
      // A press outside takes the focus to where it is.
      onClose: (reason) => reason == PopoverClose.outside
          ? widget.onShow(isOpen: false)
          : _closeToButton(),
      gap: _listGap,
      minWidth: _listMinWidth,
      mayOpenUpwards: true,
      padding: EdgeInsets.zero,
      panelKey: const ValueKey('notePicker'),
      builder: (_) => NotePicker(
        book: book,
        note: widget.note,
        maxWidth: _listMaxWidth(width),
        onChoose: (id) {
          widget.onChoose(id);
          _closeToButton();
        },
        onCreate: () {
          widget.onCreate();
          _closeToButton();
        },
        onClose: _closeToButton,
      ),
      child: button,
    );
  }

  /// From the left of the button to the right of the line, which is [width]
  /// wide, inside the border.
  double _listMaxWidth(double width) {
    final metrics = TerminalTheme.of(context).metrics;
    final before = _label.length * metrics.smallCharacter + metrics.snap(_gap);
    return width - before - 2 * metrics.hairline;
  }

  void _closeToButton() {
    _button.requestFocus();
    widget.onShow(isOpen: false);
  }
}
