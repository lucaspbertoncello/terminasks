import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/agenda_restore_button.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/resize/agenda_resize_provider.dart';

import '../fakes/fake_settings_repository.dart';
import '../pump/pump_agenda_day.dart';

/// The size that the agenda has.
AgendaSize agendaSizeOf(WidgetTester tester) {
  return tester.container().read(agendaSizeProvider);
}

/// Whether the hours or the days are dragged.
bool isSizing(WidgetTester tester) {
  return tester.container().read(agendaResizeProvider);
}

/// What was saved of the preferences, in order.
List<(SettingKey, String)> savedSettings(WidgetTester tester) {
  final settings = tester.container().read(settingsRepositoryProvider);
  return (settings as FakeSettingsRepository).written;
}

/// Whether the button that restores the size can be clicked.
bool mayRestore(WidgetTester tester) {
  final button = find.byType(AgendaRestoreButton);
  return tester.widget<AgendaRestoreButton>(button).onPressed != null;
}

/// How wide the seven days of the week of [monday] are, or of the one of
/// 24/12/2026.
List<double> dayWidthsOf(WidgetTester tester, {Day? monday}) {
  final first = monday ?? Day(2026, 12, 21);
  return [
    for (var day = 0; day < DateTime.daysPerWeek; day++)
      tester.getSize(agendaDay(first.addDays(day))).width,
  ];
}
