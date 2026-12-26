import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'look_part.dart';

/// In what the board in [font] is not where today's app has it, and why.
final class FontExceptions {
  /// The exceptions of [font], in the smallest window or in the usual one.
  const FontExceptions(this.font, {this.isSmallest = false});

  /// The font of all the text.
  final AppFont font;

  /// Whether the window is the smallest one.
  final bool isSmallest;

  static const List<String> _buttons = ['todayButton', 'newTaskButton'];

  // In the smallest window the bar at the top has less room here, and the
  // filters do not go under the view switcher.
  static const List<String> _outWhenSmallest = [
    ..._buttons,
    'week',
    'day',
    'search',
    'clearFilters',
  ];

  // In the widest font, also what comes before the search is under it.
  static const String _outWhenWidest = 'filter:status';

  // How wide the buttons of the window are: today's app does not have them.
  static const double _windowButtons = 138;

  // How wide today's app draws the two arrows, which it takes from another
  // font.
  static const double _arrows = 14.3;

  static final RegExp _afterArrows = RegExp('^hint:(2/name|[3-9])');

  // The cap of the arrows.
  static final RegExp _outAlways = RegExp(r'^hint:(2$|2/key:1$)');

  // There today's app shows no scrollbar for the 2 px that do not fit in the
  // late column, and its cards are wider.
  static final RegExp _lateCards = RegExp(
    r'^card:(books|filter)($|/title$|/description$|/move($|/arrow$))',
  );

  static final RegExp _key = RegExp(r'/key(:\d)?$');

  /// Whether [path] is compared.
  bool covers(String path) {
    if (_outAlways.hasMatch(path)) {
      return false;
    }
    // `hoje` pushes the hour down: a test of its own looks at the whole date.
    if (font == AppFont.jetbrains && path == 'date') {
      return false;
    }
    return !isSmallest ||
        !_outWhenSmallest.any(path.startsWith) &&
            !(font == AppFont.martian && path.startsWith(_outWhenWidest)) &&
            !(font == AppFont.inconsolata && _lateCards.hasMatch(path));
  }

  /// How far from today's place [path] is.
  Offset shiftOf(String path) {
    if (_buttons.any(path.startsWith)) {
      return const Offset(-_windowButtons, 0);
    }
    if (_afterArrows.hasMatch(path)) {
      // The cap has the room that the arrows take, from whatever font they
      // come.
      final key = TerminalTypography(font: font).keyName;
      return Offset(textWidth('←→', key) - _arrows, 0);
    }
    return Offset(
      0,
      font == AppFont.jetbrains && path == 'date/seconds' ? 1 : 0,
    );
  }

  /// How many rows below today's the letters of [part], called [path], stand,
  /// or null when their row tells nothing.
  int? lettersDownOf(String path, LookPart part) {
    if (_hasNoClearRow(path)) {
      return null;
    }
    if (_key.hasMatch(path)) {
      return 0;
    }
    final isLower = switch (font) {
      AppFont.jetbrains =>
        part.size == 16 ||
            const ['date/time', 'date/seconds', 'date/today'].contains(path),
      AppFont.plex =>
        part.size == 13 && !const ['date/today', 'search/field'].contains(path),
      AppFont.ubuntu => part.size == 15 && path != 'date/seconds',
      _ => false,
    };
    return isLower ? 1 : 0;
  }

  /// Whether what is written loses its ink in two rows, or below that of the
  /// letters, as `[!]`, `/` and a lone `v` do: there each system draws the foot
  /// in its own way.
  bool _hasNoClearRow(String path) {
    return switch (font) {
      AppFont.jetbrains => path == 'weekNext',
      AppFont.source || AppFont.roboto => path.endsWith('/box'),
      AppFont.space => path.endsWith('/box') || path == 'search/key',
      AppFont.ubuntu => path == 'hint:7/key:0',
      _ => false,
    };
  }

  /// How many pixels more than any part [path] may be to a side, or wider.
  ///
  /// Here each word ends on a whole pixel, and what comes after it in the line
  /// starts there: in a font whose letters are not close to one, that adds up
  /// from word to word.
  double sideSlackOf(String path) {
    final slacks = switch (font) {
      AppFont.space => const {
        'day': 1.0,
        'summary': 0.5,
        'filter': 1.5,
        'search': 1.0,
        'clearFilters': 1.5,
        'column': 0.5,
        'card': 0.5,
      },
      AppFont.inconsolata || AppFont.ubuntu => const {
        'todayButton': 1.0,
        'summary': 1.5,
        'filter': 2.5,
        'search': 2.0,
        'clearFilters': 2.5,
        'card': 0.5,
      },
      AppFont.martian => const {
        'day': 1.0,
        'todayButton': 2.5,
        'newTaskButton': 1.0,
        'summary': 1.0,
        'filter': 1.5,
        'search': 1.5,
        'clearFilters': 2.0,
        'column': 0.5,
        'card': 0.5,
      },
      _ => const <String, double>{},
    };
    return slacks.entries
            .where((slack) => path.startsWith(slack.key))
            .firstOrNull
            ?.value ??
        0;
  }
}
