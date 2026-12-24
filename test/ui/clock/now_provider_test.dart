import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';

/// A clock that the test moves, and that counts how often it was read.
final class _Clock {
  DateTime time = DateTime(2026, 12, 24, 14, 36, 20);
  int reads = 0;

  DateTime read() {
    reads++;
    return time;
  }
}

ProviderContainer _containerOn(_Clock clock) {
  return ProviderContainer.test(
    overrides: [readNowProvider.overrideWithValue(clock.read)],
  );
}

void main() {
  testWidgets('starts at the current minute', (tester) async {
    final container = _containerOn(_Clock());

    expect(container.read(nowProvider), DateTime(2026, 12, 24, 14, 36));
    container.dispose();
  });

  testWidgets('reads the clock every 15 s', (tester) async {
    final clock = _Clock();
    final container = _containerOn(clock)..read(nowProvider);
    expect(clock.reads, 1);

    await tester.pump(const Duration(milliseconds: 14999));
    expect(clock.reads, 1);

    await tester.pump(const Duration(milliseconds: 1));
    expect(clock.reads, 2);

    await tester.pump(const Duration(seconds: 15));
    expect(clock.reads, 3);
    container.dispose();
  });

  testWidgets('tells only when the minute changes', (tester) async {
    final clock = _Clock();
    final container = _containerOn(clock);
    final told = <DateTime>[];
    container.listen(nowProvider, (_, now) => told.add(now));

    clock.time = DateTime(2026, 12, 24, 14, 36, 59, 999, 999);
    await tester.pump(const Duration(seconds: 15));
    expect(told, isEmpty);

    clock.time = DateTime(2026, 12, 24, 14, 37);
    await tester.pump(const Duration(seconds: 15));
    expect(told, [DateTime(2026, 12, 24, 14, 37)]);
    container.dispose();
  });

  testWidgets('reads again when the app is shown', (tester) async {
    final clock = _Clock();
    final container = _containerOn(clock)..read(nowProvider);
    _go(tester, [AppLifecycleState.inactive, AppLifecycleState.hidden]);

    clock.time = DateTime(2026, 12, 24, 16);
    _go(tester, [AppLifecycleState.inactive]);

    expect(container.read(nowProvider), DateTime(2026, 12, 24, 16));
    container.dispose();
    _go(tester, [AppLifecycleState.resumed]);
  });

  testWidgets('reads again when the app is resumed', (tester) async {
    final clock = _Clock();
    final container = _containerOn(clock)..read(nowProvider);
    _go(tester, [AppLifecycleState.inactive]);

    clock.time = DateTime(2026, 12, 25, 8, 1);
    _go(tester, [AppLifecycleState.resumed]);

    expect(container.read(nowProvider), DateTime(2026, 12, 25, 8, 1));
    container.dispose();
  });

  testWidgets('leaves the clock alone once disposed', (tester) async {
    final clock = _Clock();
    final container = _containerOn(clock)..read(nowProvider);

    container.dispose();
    _go(tester, [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    // A timer still pending would fail the test too.
    await tester.pump(const Duration(seconds: 30));

    expect(clock.reads, 1);
  });
}

void _go(WidgetTester tester, List<AppLifecycleState> states) {
  states.forEach(tester.binding.handleAppLifecycleStateChanged);
}
