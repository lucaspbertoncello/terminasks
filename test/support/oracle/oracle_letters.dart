import 'package:terminasks/domain/settings/app_font.dart';

import 'oracle_file.dart';

/// How today's app writes in a font.
///
/// `width`: of one character, at size 1. `rows`: the first row without the ink
/// of an `H`, from the top of its line, for each `size/line`. `ink`: how much
/// each weight spends, over the regular one.
typedef OracleLetters = ({
  double width,
  Map<String, int> rows,
  Map<int, double> ink,
});

/// What was measured of the letters of [font].
OracleLetters oracleLetters(AppFont font) {
  final file = readOracleFile('font_letters.json') as Map<String, Object?>;
  final fields = file[font.code] as Map<String, Object?>;
  final ink = fields['ink'] as Map<String, Object?>;
  return (
    width: fields['width'] as double,
    rows: (fields['rows'] as Map<String, Object?>).cast(),
    ink: {
      for (final MapEntry(key: weight, :value) in ink.entries)
        int.parse(weight): (value as num).toDouble(),
    },
  );
}
