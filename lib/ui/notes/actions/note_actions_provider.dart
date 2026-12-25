import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/actions/note_actions.dart';

/// What the person may do to the notes and their folders.
final Provider<NoteActions> noteActionsProvider = Provider(NoteActions.new);
