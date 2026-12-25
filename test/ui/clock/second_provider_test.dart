import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/ui/clock/second_provider.dart';

/// A clock that starts at 14:36:00.300, runs with the time of the test and can
/// be set by hand.
final class _Clock {
  _Clock(this._tester) : _start = _tester.binding.clock.now();

  final WidgetTester _tester;
  final DateTime _start;
  Duration ahead = Duration.zero;
  int reads = 0;

  DateTime read() {
    reads++;
    final elapsed = _tester.binding.clock.now().difference(_start);
    return DateTime(2026, 12, 24, 14, 36, 0, 300).add(elapsed + ahead);
  }
}

DateTime _at(int minute, int second) {
  return DateTime(2026, 12, 24, 14, minute, second);
}

ProviderContainer _containerOn(_Clock clock) {
  return ProviderContainer.test(
    overrides: [readNowProvider.overrideWithValue(clock.read)],
  );
}

/// Writes down in the list each second that is told.
List<DateTime> _toldBy(ProviderContainer container) {
  final told = <DateTime>[];
  container.listen(secondProvider, (_, second) => told.add(second));
  return told;
}

void _go(WidgetTester tester, List<AppLifecycleState> states) {
  states.forEach(tester.binding.handleAppLifecycleStateChanged);
}

const List<AppLifecycleState> _toHidden = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
];

const List<AppLifecycleState> _toResumed = [
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  testWidgets('tells each second as it starts on the clock', (tester) async {
    final container = _containerOn(_Clock(tester));
    final told = _toldBy(container);
    expect(container.read(secondProvider), _at(36, 0));

    await tester.pump(const Duration(milliseconds: 699));
    expect(told, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(told, [_at(36, 1)]);

    await tester.pump(const Duration(milliseconds: 999));
    expect(told, hasLength(1));

    await tester.pump(const Duration(milliseconds: 1));
    expect(told, [_at(36, 1), _at(36, 2)]);
    container.dispose();
  });

  testWidgets('goes back to the start of the second after a late '
      'tick', (tester) async {
    final clock = _Clock(tester);
    final container = _containerOn(clock);
    final told = _toldBy(container);

    // The clock is found 400 ms into the second.
    clock.ahead = const Duration(milliseconds: 400);
    await tester.pump(const Duration(milliseconds: 700));
    expect(told, [_at(36, 1)]);

    await tester.pump(const Duration(milliseconds: 599));
    expect(told, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(told, [_at(36, 1), _at(36, 2)]);
    container.dispose();
  });

  testWidgets('stops while the app is hidden and is right at once when it '
      'comes back', (tester) async {
    final clock = _Clock(tester);
    final container = _containerOn(clock);
    final told = _toldBy(container);

    _go(tester, _toHidden);
    final reads = clock.reads;
    await tester.pump(const Duration(minutes: 5));
    expect(told, isEmpty);
    expect(clock.reads, reads);

    _go(tester, _toResumed);
    expect(told, [_at(41, 0)]);
    await tester.pump(const Duration(milliseconds: 700));
    expect(told, [_at(41, 0), _at(41, 1)]);
    container.dispose();
  });

  testWidgets('goes on while the app is visible without the focus', (
    tester,
  ) async {
    final container = _containerOn(_Clock(tester));
    final told = _toldBy(container);

    _go(tester, [AppLifecycleState.inactive]);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(seconds: 1));

    expect(told, [_at(36, 1), _at(36, 2)]);
    container.dispose();
  });

  testWidgets('runs when it is first watched with the app visible without the '
      'focus', (tester) async {
    _go(tester, [AppLifecycleState.inactive]);
    final container = _containerOn(_Clock(tester));
    final told = _toldBy(container);

    await tester.pump(const Duration(milliseconds: 700));

    expect(told, [_at(36, 1)]);
    container.dispose();
  });

  testWidgets('waits for the app to be shown when it is first watched '
      'hidden', (tester) async {
    _go(tester, _toHidden);
    final container = _containerOn(_Clock(tester));
    final told = _toldBy(container);

    await tester.pump(const Duration(seconds: 10));
    expect(told, isEmpty);

    _go(tester, _toResumed);
    expect(told, [_at(36, 10)]);
    container.dispose();
  });

  testWidgets('follows a clock that is set ten minutes back', (tester) async {
    final clock = _Clock(tester);
    final container = _containerOn(clock);
    final told = _toldBy(container);

    clock.ahead = const Duration(minutes: -10);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(seconds: 1));

    expect(told, [_at(26, 1), _at(26, 2)]);
    container.dispose();
  });

  testWidgets('is let go, with its timer, when nobody watches', (tester) async {
    final clock = _Clock(tester);
    final container = _containerOn(clock);
    final subscription = container.listen(secondProvider, (_, _) {});

    subscription.close();
    await tester.pump(Duration.zero);

    final reads = clock.reads;
    // Coming back would read the clock.
    _go(tester, [..._toHidden, ..._toResumed]);
    // A timer still pending would fail the test too.
    await tester.pump(const Duration(seconds: 10));
    expect(clock.reads, reads);
  });
}
