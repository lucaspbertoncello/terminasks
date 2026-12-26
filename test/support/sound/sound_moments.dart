import 'package:terminasks/ui/sound/app_sound.dart';

import '../oracle/oracle_file.dart';

/// The groups of moments that were measured in today's app.
Set<String> soundGroups() {
  final measured = readOracleFile('sound_moments.json') as Map<String, Object?>;
  return measured.keys.toSet();
}

/// What today's app plays in each moment of [group], by the name of the moment.
///
/// Throws an [ArgumentError] when the group was not measured.
Map<String, List<AppSound>> soundMoments(String group) {
  final measured = readOracleFile('sound_moments.json') as Map<String, Object?>;
  final moments = measured[group];
  if (moments == null) {
    throw ArgumentError.value(group, 'group', 'It was not measured');
  }
  return {
    for (final moment in oracleEntries(moments))
      moment['name'] as String: [
        for (final sound in moment['sounds'] as List<Object?>)
          AppSound.values.byName(sound as String),
      ],
  };
}
