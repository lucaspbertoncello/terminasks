import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/page/note_page.dart';
import 'package:terminasks/ui/notes/page/view_page_actions.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/text/note_text_view.dart';

/// The page of a note of the book. Who shows it gives each note its own key:
/// the field of the title and the text belong to one note.
class NotePageView extends ConsumerStatefulWidget {
  /// Creates the page of the note [id], as high as its room.
  const NotePageView({required this.id, super.key});

  /// The open note.
  final String id;

  @override
  ConsumerState<NotePageView> createState() => _NotePageViewState();
}

class _NotePageViewState extends ConsumerState<NotePageView> {
  final GlobalKey<NoteTextViewState> _text = GlobalKey();

  // Always the same: the book changes with each letter of the title, and the
  // text is not made again for it.
  late final Widget _textView = NoteTextView(key: _text, noteId: widget.id);

  /// An empty note that is asked for again, as it is read, is to be written.
  void _writeWhenAskedAgain() {
    ref.listen(notesPanelProvider.select((it) => it.openings), (_, _) {
      final text = _text.currentState;
      final isAsked = ref.read(notesPanelProvider).noteId == widget.id;
      if (isAsked && text != null && text.isBlank) {
        text.write();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _writeWhenAskedAgain();
    final id = widget.id;
    final book = ref.watch(lastBookProvider);
    final note = book?.find(id);
    if (book == null || note == null) {
      return const SizedBox.shrink();
    }
    final prompt = ref.watch(notesPanelProvider.select((it) => it.prompt));
    return NotePage(
      note: note,
      folders: book.folders,
      isAsking: prompt is AskingAboutOpenNote,
      actions: ViewPageActions(context, ref, id, text: _text),
      text: _textView,
    );
  }
}
