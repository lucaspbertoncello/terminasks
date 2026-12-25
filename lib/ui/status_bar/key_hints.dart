import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/status_bar/key_hints_layout.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The keys most used, on the status bar. It fills the room it is given and
/// cuts what does not fit.
///
/// The screen reader skips them: the help has every key.
class KeyHints extends StatelessWidget {
  /// Creates the line of the hints.
  const KeyHints({super.key});

  static const List<KeyHint> _hints = [
    (keys: ['[', ']'], name: 'dia'),
    (keys: ['hjkl'], name: 'navegar'),
    (keys: ['shift', '←→'], name: 'mover'),
    (keys: ['x'], name: 'concluir'),
    (keys: ['enter'], name: 'editar'),
    (keys: ['n'], name: 'nova'),
    (keys: ['/'], name: 'buscar'),
    (keys: ['?'], name: 'ajuda'),
  ];

  @override
  Widget build(BuildContext context) {
    final places = placeKeyHints(TerminalTheme.of(context).metrics, _hints);
    return ExcludeSemantics(
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            for (final (index, place) in places.indexed)
              Positioned(
                left: place.left,
                top: 0,
                bottom: 0,
                width: place.width,
                child: _Hint(
                  _hints[index],
                  place,
                  key: ValueKey('hint:$index'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The caps of a hint and its name, each one in its place.
class _Hint extends StatelessWidget {
  const _Hint(this.hint, this.place, {super.key});

  final KeyHint hint;
  final KeyHintPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return Stack(
      // The rounding of a width may leave a letter a fraction outside.
      clipBehavior: Clip.none,
      children: [
        for (final (index, left) in place.caps.indexed)
          Positioned(
            left: left,
            child: KeyCap(hint.keys[index], key: ValueKey('key:$index')),
          ),
        Positioned(
          left: place.name,
          child: Text(
            hint.name,
            key: const ValueKey('name'),
            softWrap: false,
            style: theme.typography.small.copyWith(color: theme.colors.fg3),
          ),
        ),
      ],
    );
  }
}
