import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/notice/note_notices.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/page/note_page.dart';
import 'package:terminasks/ui/notes/page/view_page_actions.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_text_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The page of a note of the book. Who shows it gives each note its own key:
/// the field of the title belongs to one note.
class NotePageView extends ConsumerWidget {
  /// Creates the page of the note [id], as high as its room.
  const NotePageView({required this.id, super.key});

  /// The open note.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      actions: ViewPageActions(context, ref, id),
      text: ref.watch(noteTextProvider(id)).hasError
          ? const _UnreadText()
          : const SizedBox.expand(),
    );
  }
}

/// What is said in the place of a text that could not be read.
class _UnreadText extends StatelessWidget {
  const _UnreadText();

  static const double _above = 16;
  static const double _side = 18;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_side),
        vertical: metrics.snap(_above),
      ),
      child: Text(
        notesReadFailureText,
        style: theme.typography.body.copyWith(color: theme.colors.fg3),
      ),
    );
  }
}
