import 'day_copies.dart';

/// What the person is told once the [copyOfYesterday] took the place of the
/// data.
const String yesterdayRestoredText =
    'restaurei a cópia de 23/12, 08:12 · a de agora ficou guardada';

/// Why another program does not let the data be swapped.
const String inUseText = 'outro programa está usando o arquivo';

/// Why the data themselves do not open.
const String brokenDataText = 'o arquivo está estragado';

/// What the person is told when a copy did not take the place of the data,
/// because of [reason].
String notSwappedBecause(String reason) {
  return 'não consegui trocar: $reason · '
      'os seus dados continuam como estavam';
}
