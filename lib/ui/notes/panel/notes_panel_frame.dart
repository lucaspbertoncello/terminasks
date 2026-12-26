import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The panel: its ground, its left border and its shadow, with [head] above
/// [child].
///
/// It is 480 px wide, or the whole of a room that is narrower, and as high as
/// the room.
class NotesPanelFrame extends StatelessWidget {
  /// Creates the panel.
  const NotesPanelFrame({required this.head, required this.child, super.key});

  static const double _width = 480;

  // The shadow of today: `-24px 0 48px -28px`.
  static const double _shadowLeft = -24;
  static const double _shadowBlur = 48;
  static const double _shadowSpread = -28;

  static const String _label = 'Notas';

  /// What stays at the top.
  final Widget head;

  /// What takes the rest of the height.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final colors = theme.colors;
    final shadow = browserShadow(
      color: colors.shadow,
      down: 0,
      blur: _shadowBlur,
      spread: _shadowSpread,
    ).copyWith(offset: const Offset(_shadowLeft, 0));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _label,
      child: Container(
        key: const ValueKey('notes'),
        width: metrics.snap(_width),
        decoration: BoxDecoration(
          color: colors.bg1,
          border: Border(
            left: BorderSide(color: colors.line2, width: metrics.hairline),
          ),
          boxShadow: [shadow],
        ),
        // By where they are, a row scrolled past the head would come before it.
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FocusPlace(0, child: head),
              Expanded(child: FocusPlace(1, child: child)),
            ],
          ),
        ),
      ),
    );
  }
}
