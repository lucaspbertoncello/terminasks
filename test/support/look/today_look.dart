import 'dart:ui';

import '../oracle/oracle_file.dart';
import 'look_lines.dart';
import 'look_part.dart';

/// The screen of today's app in one state, measured part by part.
final class TodayLook {
  TodayLook._({
    required this.window,
    required this.parts,
    required this.lines,
    required this.inks,
    required this.areas,
    required this.scroll,
  });

  /// Reads the [state] of [file], such as `board` or `filters`.
  ///
  /// Throws an [ArgumentError] when it was not measured.
  factory TodayLook.read(String state, {String file = 'board_look.json'}) {
    final measured = readOracleFile(file) as Map<String, Object?>;
    final look = (measured['states'] as Map<String, Object?>)[state];
    if (look == null) {
      throw ArgumentError.value(state, 'state', 'It was not measured');
    }
    look as Map<String, Object?>;
    final {'window': window, 'parts': parts} = look;
    final [width, height] = (window as List<Object?>).cast<num>();
    return TodayLook._(
      window: Size(width.toDouble(), height.toDouble()),
      parts: {
        for (final MapEntry(key: path, value: part)
            in (parts as Map<String, Object?>).entries)
          path: LookPart.fromJson(part as Map<String, Object?>),
      },
      lines: lookLines(look['lines']),
      inks: lookInks(look['inks']),
      areas: lookAreas(look['areas']),
      scroll: (look['scroll'] as num?)?.toDouble() ?? 0,
    );
  }

  /// The parts of [base] with those measured here in their place, for a state
  /// in which only some parts were measured: the others say what is around
  /// them.
  TodayLook over(TodayLook base) {
    return TodayLook._(
      window: window,
      parts: {...base.parts, ...parts},
      lines: lines,
      inks: inks,
      areas: areas,
      scroll: scroll,
    );
  }

  /// The same look with the part [name], and what is in it, called by the name
  /// of its [owner] too, for a screen that has something else of that name.
  TodayLook within(String owner, String name) {
    bool isOfIt(String path) => path == name || path.startsWith('$name/');
    return TodayLook._(
      window: window,
      parts: {
        for (final MapEntry(key: path, value: part) in parts.entries)
          isOfIt(path) ? '$owner/$path' : path: part,
      },
      lines: lines,
      inks: inks,
      areas: areas,
      scroll: scroll,
    );
  }

  /// The size of the window that was measured.
  final Size window;

  /// The parts by their paths, as in `card:essay/title`.
  final Map<String, LookPart> parts;

  /// The lines of the text of a note, as they are on the screen. Empty where no
  /// text was measured.
  final List<LookLine> lines;

  /// Every stretch of that text, with its look in the dark tone.
  final List<LookInk> inks;

  /// The links and the boxes in it.
  final List<LookArea> areas;

  /// How far it was scrolled.
  final double scroll;
}
