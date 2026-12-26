import 'dart:ui';

import '../oracle/oracle_file.dart';
import 'look_part.dart';

/// The screen of today's app in one state, measured part by part.
final class TodayLook {
  TodayLook._({required this.window, required this.parts});

  /// Reads the [state] of [file], such as `board` or `filters`.
  ///
  /// Throws an [ArgumentError] when it was not measured.
  factory TodayLook.read(String state, {String file = 'board_look.json'}) {
    final measured = readOracleFile(file) as Map<String, Object?>;
    final look = (measured['states'] as Map<String, Object?>)[state];
    if (look == null) {
      throw ArgumentError.value(state, 'state', 'It was not measured');
    }
    final {'window': window, 'parts': parts} = look as Map<String, Object?>;
    final [width, height] = (window as List<Object?>).cast<num>();
    return TodayLook._(
      window: Size(width.toDouble(), height.toDouble()),
      parts: {
        for (final MapEntry(key: path, value: part)
            in (parts as Map<String, Object?>).entries)
          path: LookPart.fromJson(part as Map<String, Object?>),
      },
    );
  }

  /// The parts of [base] with those measured here in their place, for a state
  /// in which only some parts were measured: the others say what is around
  /// them.
  TodayLook over(TodayLook base) {
    return TodayLook._(window: window, parts: {...base.parts, ...parts});
  }

  /// The size of the window that was measured.
  final Size window;

  /// The parts by their paths, as in `card:essay/title`.
  final Map<String, LookPart> parts;
}
