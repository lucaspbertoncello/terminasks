/// How long [minutes] are, as `30min`, `1h` or `1h15`.
String lengthText(int minutes) {
  final hours = minutes ~/ Duration.minutesPerHour;
  final rest = minutes % Duration.minutesPerHour;
  if (hours == 0) {
    return '${rest}min';
  }
  return rest == 0 ? '${hours}h' : '${hours}h${'$rest'.padLeft(2, '0')}';
}
