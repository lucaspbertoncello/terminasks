import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/layer_transition.dart';

import '../../../support/pump/pump_themed.dart';

/// A box that tells each time it is built.
class _CountedBox extends StatelessWidget {
  const _CountedBox(this.onBuild);

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const SizedBox(width: 100, height: 100);
  }
}

Future<void> _wait(WidgetTester tester, int milliseconds) {
  return tester.pump(Duration(milliseconds: milliseconds));
}

void main() {
  testWidgets('the box is painted on its way in and out, and never built '
      'again', (tester) async {
    var builds = 0;
    final box = _CountedBox(() => builds++);
    final isLeaving = ValueNotifier(false);
    addTearDown(isLeaving.dispose);
    await pumpThemed(
      tester,
      ValueListenableBuilder(
        valueListenable: isLeaving,
        builder: (_, isLeaving, _) => LayerTransition(
          isLeaving: isLeaving,
          arrival: const Duration(milliseconds: 280),
          way: 10,
          child: box,
        ),
      ),
    );
    expect(builds, 1);

    // In the middle of the way in, and once it is in its place.
    for (final time in [100, 100, 100, 100]) {
      await _wait(tester, time);
    }
    expect(builds, 1);

    isLeaving.value = true;
    await tester.pump();
    for (final time in [60, 60, 60, 60]) {
      await _wait(tester, time);
    }
    expect(builds, 1);
  });
}
