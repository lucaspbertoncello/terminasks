import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/panel/back_to_list.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/scroll/is_scroll_key.dart';

/// Hears the keys of the panel of the notes while the focus is in it. Escape
/// closes what is open in it, one thing at a time, and then the panel.
class NotesPanelKeys extends ConsumerWidget {
  /// Creates the keys around the panel, which is [child].
  const NotesPanelKeys({required this.child, super.key});

  /// What the keys are heard from.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HearKeys(onKey: (event) => _hear(event, ref), child: child);
  }

  KeyEventResult _hear(KeyEvent event, WidgetRef ref) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (_isEscape(event)) {
      // A held key is used, and closes one thing.
      if (event is KeyDownEvent) {
        _closeOne(ref);
      }
      return KeyEventResult.handled;
    }
    // They are of the panel also where nothing scrolls.
    return isScrollKey(event) ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  static bool _isEscape(KeyEvent event) {
    return event.logicalKey == LogicalKeyboardKey.escape &&
        !hasCommandKey(HardwareKeyboard.instance.logicalKeysPressed);
  }

  static void _closeOne(WidgetRef ref) {
    final panel = ref.read(notesPanelProvider.notifier);
    final state = ref.read(notesPanelProvider);
    if (state.prompt != null) {
      panel.ask(null);
    } else if (shownNoteOf(state, ref.read(lastBookProvider)) != null) {
      backToList(ref);
    } else {
      panel.close();
    }
  }
}
