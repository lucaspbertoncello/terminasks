import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/shell/app_mode_provider.dart';
import 'package:terminasks/ui/status_bar/app_mode.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/motion/day_scene.dart';
import '../../support/motion/last_minute.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_notes.dart';
import '../../support/pump/pump_toasts.dart';

void _expectOpenWith(WidgetTester tester, String text) {
  expect(commandLine, findsOne);
  expect(commandText(tester).text, text);
  expect(hasFocus(tester, commandLine), isTrue);
}

void main() {
  testWidgets('another window takes the keyboard and gives it back, and the '
      'line keeps its text', (tester) async {
    // In a test, the focus only follows the window after it is asked to.
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    await pumpDay(tester);
    await openCommandLine(tester);
    await writeText(tester, 'fonte pl');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await settleLayer(tester);
    expect(hasFocus(tester, commandLine), isFalse);
    expect(commandText(tester).text, 'fonte pl');
    expect(hintNames(tester), ['fonte plex']);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleLayer(tester);
    _expectOpenWith(tester, 'fonte pl');
  }, variant: onWindows);

  testWidgets('with the notes open, it opens over their mode, and they stay '
      'open when it closes', (tester) async {
    final container = await pumpNotes(tester);
    AppMode mode() => container.read(appModeProvider);
    expect(mode(), AppMode.insert);

    await openCommandLine(tester);
    expect(mode(), AppMode.command);
    expect(notesPanel, findsOne);
    expect(hasFocus(tester, commandLine), isTrue);

    layersOf(tester).finish();
    await settleLayer(tester);
    expect(mode(), AppMode.insert);
    expect(container.read(notesPanelProvider).isOpen, isTrue);
    expect(notesPanel, findsOne);
  }, variant: onWindows);

  testWidgets('a message told meanwhile is not on the bar, and is there once '
      'the line closes, for the time that is left', (tester) async {
    final container = await pumpDay(tester);
    await openCommandLine(tester);

    container
        .read(statusMessageProvider.notifier)
        .show('salvo', duration: const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('salvo'), findsNothing);

    layersOf(tester).finish();
    await tester.pump();
    expect(find.text('salvo'), findsOne);
    await tester.pump(const Duration(milliseconds: 3900));
    expect(find.text('salvo'), findsOne);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('salvo'), findsNothing);
  }, variant: onWindows);

  testWidgets('it stays open, with its text and the focus, when the day '
      'turns', (tester) async {
    final (container, clock) = await pumpLastMinute(tester);
    await openCommandLine(tester);
    await writeText(tester, 'hoje');

    await strike(tester, clock);
    await letLeave(tester);
    await settleTurn(tester);

    expect(container.read(todayProvider), friday);
    expect(container.openCode, friday.code);
    _expectOpenWith(tester, 'hoje');
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('a notice floats over the suggestions', (tester) async {
    final container = await pumpDay(tester, physicalSize: const Size(980, 640));
    container.read(toastProvider.notifier).show('tarefa excluída');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final notice = tester.getRect(shownToasts).deflate(4);
    final before = await _inside(tester, notice);

    await openCommandLine(tester);
    expect(tester.getRect(hintsBox).overlaps(notice), isTrue);

    expect(await _inside(tester, notice), before);
    await tester.pump(const Duration(seconds: 8));
  }, variant: onWindows);
}

/// The colors of the pixels in [place].
Future<List<Color>> _inside(WidgetTester tester, Rect place) async {
  final photo = await capturePixels(tester);
  return [
    for (var x = place.left.ceil(); x < place.right.floor(); x++)
      ...photo.column(x).sublist(place.top.ceil(), place.bottom.floor()),
  ];
}
