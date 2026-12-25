import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_view.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The panel of the notes while it is open. It comes from the right as it
/// appears, and leaves at once.
class NotesPanel extends ConsumerWidget {
  /// Creates the panel, which takes no room while it is closed.
  const NotesPanel({super.key});

  // From how far to the right it comes.
  static const double _way = 24;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(notesPanelProvider.select((panel) => panel.isOpen))) {
      return const SizedBox.shrink();
    }
    final motion = TerminalTheme.of(context).motion;
    // The board under it is not drawn again as it comes.
    return RepaintBoundary(
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: motion.panelIn,
        curve: motion.glide,
        builder: (_, shown, panel) => Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset((1 - shown) * _way, 0),
            child: panel,
          ),
        ),
        child: const NotesPanelView(),
      ),
    );
  }
}
