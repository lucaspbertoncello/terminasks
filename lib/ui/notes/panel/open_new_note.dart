import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_focus_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

/// Creates a note in [folderId], or at the root without it, and opens it, with
/// the focus on its title, all selected, which gets it once the note is saved.
/// The folder opens to show it. While one is on its way, no other is created.
///
/// The focus is awaited from the start: a person who takes it out of the panel
/// meanwhile keeps it there. A note that is refused, or saved after [context]
/// left the screen, changes nothing on it.
Future<void> openNewNote(
  BuildContext context,
  WidgetRef ref, {
  String? folderId,
}) async {
  final panel = ref.read(notesPanelProvider.notifier);
  final panelFocus = ref.read(notesPanelFocusProvider);
  final actions = ref.read(noteActionsProvider);
  final focus = NotesFocus.maybeOf(context);
  final asker = focus?.current;
  focus?.give(noteTitlePlace, selectsText: true);
  // Asked for again: the click has let the awaited focus go.
  if (actions.isAddingNote) {
    return;
  }
  final id = await actions.addNote(folderId: folderId);
  if (!context.mounted) {
    return;
  }
  if (id == null) {
    // Still awaited: the person has not taken the focus somewhere else.
    if (focus?.awaited.value == noteTitlePlace) {
      asker == null ? focus?.forget() : focus?.give(asker);
    }
    return;
  }
  final isInPanel = panelFocus.hasFocus;
  if (folderId != null) {
    panel.unfold(folderId);
  }
  panel.openNote(id);
  if (isInPanel) {
    focus?.give(noteTitlePlace, selectsText: true);
  }
}
