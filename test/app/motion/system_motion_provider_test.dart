import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/motion/asks_for_less_motion_provider.dart';
import 'package:terminasks/app/motion/system_motion_provider.dart';

void main() {
  for (final isAsked in [true, false]) {
    testWidgets('starts with what the system says: $isAsked', (tester) async {
      final container = _containerOver(() => isAsked);

      expect(container.read(systemMotionProvider), isAsked);
      container.dispose();
    });
  }

  testWidgets('asks the system again each time the app comes back', (
    tester,
  ) async {
    var isAsked = false;
    final container = _containerOver(() => isAsked);
    final told = <bool>[];
    container.listen(systemMotionProvider, (_, isLess) => told.add(isLess));

    for (final next in [true, false]) {
      isAsked = next;
      _go(tester, [AppLifecycleState.inactive]);
      await tester.pump();
      expect(container.read(systemMotionProvider), !next);

      _go(tester, [AppLifecycleState.resumed]);
      await tester.pump();
      expect(container.read(systemMotionProvider), next);
    }
    expect(told, [true, false]);
    container.dispose();
  });

  testWidgets('leaves the system alone once disposed', (tester) async {
    var reads = 0;
    final container = _containerOver(() {
      reads++;
      return false;
    });
    container.read(systemMotionProvider);

    container.dispose();
    _go(tester, [AppLifecycleState.inactive, AppLifecycleState.resumed]);

    expect(reads, 1);
  });
}

ProviderContainer _containerOver(bool Function() asksForLessMotion) {
  return ProviderContainer.test(
    overrides: [asksForLessMotionProvider.overrideWithValue(asksForLessMotion)],
  );
}

void _go(WidgetTester tester, List<AppLifecycleState> states) {
  states.forEach(tester.binding.handleAppLifecycleStateChanged);
}
