import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/shell/window_cursor_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/sound/recorded_sounds.dart';

/// The views of the app, one of which may also leave with nobody asking.
class _LeavingView extends ViewNotifier {
  void leave() => state = AppView.board;
}

/// All that ends a drag, and how it does.
final Map<String, Future<void> Function(WidgetTester, SizeInHand)> _ends = {
  'the button that is let go': (_, hand) => hand.drop(),
  'a mouse that the system takes away': (_, hand) => hand.loseMouse(),
  'the right button': (_, hand) => hand.pressRight(),
  'another window that takes the focus': (tester, _) => loseWindow(tester),
  'the window that is hidden': (tester, _) async => hideWindow(tester),
  'the agenda that leaves the screen': (tester, _) async {
    final views = tester.container().read(viewProvider.notifier);
    (views as _LeavingView).leave();
    await tester.pump();
    expect(agendaPane, findsNothing);
  },
};

void main() {
  for (final (:name, :placeOf, :way, cursor: _, :key) in agendaGrips) {
    for (final MapEntry(key: cause, value: end) in _ends.entries) {
      testWidgets('$cause leaves $name in the size that it has, which is '
          'saved', (tester) async {
        final container = await pumpAgendaDay(
          tester,
          overrides: [viewProvider.overrideWith(_LeavingView.new)],
        );
        final before = agendaSizeOf(tester);
        final hand = await SizeInHand.press(tester, placeOf(tester));
        await hand.bringBy(way);
        final size = agendaSizeOf(tester);
        expect(size, isNot(before));
        expect(isSizing(tester), isTrue);

        await end(tester, hand);
        await tester.idle();

        expect(isSizing(tester), isFalse);
        expect(container.read(windowCursorProvider), isNull);
        expect(agendaSizeOf(tester), size);
        expect(savedSettings(tester).single.$1, key);

        await hand.bringBy(way * 3);
        await hand.release();
        await tester.pump();
        expect(agendaSizeOf(tester), size);
        expect(savedSettings(tester), hasLength(1));
      }, variant: onWindows);
    }

    testWidgets('an app that closes with $name in the hand asks for nothing '
        'more', (tester) async {
      await pumpAgendaDay(tester);
      final hand = await SizeInHand.press(tester, placeOf(tester));
      await hand.bringBy(way);

      await tester.pumpWidget(const SizedBox());
      await tester.idle();

      expect(tester.takeException(), isNull);
      await hand.release();
    }, variant: onWindows);
  }

  for (final (limit, beyond) in [
    (96, const Offset(0, 30)),
    (32, const Offset(0, -30)),
  ]) {
    testWidgets('hours of $limit px are heard when they are let go with '
        'another size, and not when they were dragged beyond it', (
      tester,
    ) async {
      final sounds = RecordedSounds();
      final container = await pumpAgendaDay(tester, playSound: sounds.play);
      final size = container.read(agendaSizeProvider.notifier);

      Future<void> dragFromLimit(Offset way) async {
        size.setHourHeight(limit.toDouble());
        await tester.pump();
        sounds.clear();
        final hand = await SizeInHand.press(tester, onTheHours(tester));
        await hand.bringBy(way);
        expect(isSizing(tester), isTrue);
        await hand.drop();
      }

      await dragFromLimit(-beyond);
      expect(agendaSizeOf(tester).hourHeight, isNot(limit));
      expect(sounds.asked, [AppSound.drop]);

      await dragFromLimit(beyond);
      expect(agendaSizeOf(tester).hourHeight, limit);
      expect(sounds.asked, isEmpty);
    }, variant: onWindows);
  }
}
