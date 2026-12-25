import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/platform/window_visibility.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _usual = Duration(milliseconds: 2600);
const Duration _long = Duration(seconds: 7);

void main() {
  late ProviderContainer container;
  late StatusMessageNotifier messages;

  setUp(() {
    container = ProviderContainer.test();
    messages = container.read(statusMessageProvider.notifier);
  });

  String? shown() => container.read(statusMessageProvider)?.text;

  /// Expects [text] to be on the bar for exactly [time] more.
  Future<void> expectFor(
    WidgetTester tester,
    String text,
    Duration time,
  ) async {
    expect(shown(), text);
    await tester.pump(time - _instant);
    expect(shown(), text);
    await tester.pump(_instant);
    expect(shown(), isNot(text));
  }

  testWidgets('with nothing on the bar, it shows at once', (tester) async {
    messages.showWhenFree('sem cópia');

    final message = container.read(statusMessageProvider);
    expect(message?.kind, StatusMessageKind.info);
    expect(tester.takeAnnouncements().single.message, 'sem cópia');
    await expectFor(tester, 'sem cópia', _usual);
    expect(shown(), isNull);
  });

  testWidgets('waits for the message on the bar, and is announced only as it '
      'comes', (tester) async {
    messages
      ..show('salvo')
      ..showWhenFree(
        'falhou',
        kind: StatusMessageKind.failure,
        duration: _long,
      );
    expect(tester.takeAnnouncements().single.message, 'salvo');

    await expectFor(tester, 'salvo', _usual);

    final message = container.read(statusMessageProvider);
    expect(message?.kind, StatusMessageKind.failure);
    expect(tester.takeAnnouncements().single.message, 'falhou');
    await expectFor(tester, 'falhou', _long);
    expect(shown(), isNull);
  });

  testWidgets('two that wait come in the order they were asked', (
    tester,
  ) async {
    messages
      ..show('salvo')
      ..showWhenFree('primeira')
      ..showWhenFree('segunda');

    await expectFor(tester, 'salvo', _usual);
    await expectFor(tester, 'primeira', _usual);
    await expectFor(tester, 'segunda', _usual);
    expect(shown(), isNull);
  });

  testWidgets('one that was cut short comes back with its whole time, before '
      'the ones that wait', (tester) async {
    messages
      ..showWhenFree('falhou', duration: _long)
      ..showWhenFree('segunda');
    await tester.pump(const Duration(seconds: 1));

    messages.show('salvo');

    await expectFor(tester, 'salvo', _usual);
    await expectFor(tester, 'falhou', _long);
    await expectFor(tester, 'segunda', _usual);
    expect(shown(), isNull);
  });

  testWidgets('one that had its whole time does not come back', (tester) async {
    messages.showWhenFree('falhou');
    await expectFor(tester, 'falhou', _usual);

    messages.show('salvo');

    await expectFor(tester, 'salvo', _usual);
    expect(shown(), isNull);
  });

  testWidgets('what the person did passes ahead as often as it comes', (
    tester,
  ) async {
    messages
      ..show('salvo')
      ..showWhenFree('falhou');
    await tester.pump(const Duration(seconds: 1));

    messages.show('modo claro');

    await expectFor(tester, 'modo claro', _usual);
    await expectFor(tester, 'falhou', _usual);
    expect(shown(), isNull);
  });

  testWidgets('with the window hidden it is kept, and has its whole time from '
      'the return', (tester) async {
    hideWindow(tester);

    messages
      ..showWhenFree('falhou', duration: _long)
      ..showWhenFree('segunda');
    await tester.pump(const Duration(minutes: 10));
    expect(shown(), isNull);
    expect(tester.takeAnnouncements(), isEmpty);

    showWindow(tester);
    expect(tester.takeAnnouncements().single.message, 'falhou');
    await expectFor(tester, 'falhou', _long);
    await expectFor(tester, 'segunda', _usual);
    expect(shown(), isNull);
  });

  testWidgets('one that the window hid comes back with its whole time', (
    tester,
  ) async {
    messages.showWhenFree('falhou', duration: _long);
    await tester.pump(const Duration(seconds: 1));

    hideWindow(tester);
    await tester.pump(const Duration(minutes: 10));
    showWindow(tester);

    await expectFor(tester, 'falhou', _long);
    expect(shown(), isNull);
  });

  testWidgets('one that waits does not come while the window is hidden, nor '
      'cuts short what is on the bar at the return', (tester) async {
    messages
      ..show('salvo', duration: _long)
      ..showWhenFree('falhou')
      ..showWhenFree('segunda');
    hideWindow(tester);
    await tester.pump(const Duration(seconds: 1));
    showWindow(tester);
    expect(shown(), 'salvo');

    hideWindow(tester);
    await tester.pump(_long);
    expect(shown(), isNull);

    showWindow(tester);
    await expectFor(tester, 'falhou', _usual);
    await expectFor(tester, 'segunda', _usual);
  });

  testWidgets('leaves nothing behind when disposed', (tester) async {
    messages
      ..showWhenFree('falhou')
      ..showWhenFree('segunda');
    expect(shown(), 'falhou');

    container.dispose();

    // Whoever still heard the window would change what is not there any more,
    // and a timer still pending at the end fails the test.
    hideWindow(tester);
    showWindow(tester);
  });
}
