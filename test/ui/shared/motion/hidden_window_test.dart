import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/motion/hidden_window.dart';

import '../../../support/platform/window_visibility.dart';

/// Follows the window until the test ends, and writes down in [told] each time
/// it is hidden.
HiddenWindow _follow(List<String> told) {
  final window = HiddenWindow(onHide: () => told.add('hidden'));
  addTearDown(window.dispose);
  return window;
}

void main() {
  testWidgets('the window is hidden until its first frame ends', (
    tester,
  ) async {
    final told = <String>[];
    final window = _follow(told);
    expect(window.isHidden, isFalse);

    hideWindow(tester);
    expect(window.isHidden, isTrue);
    expect(told, ['hidden']);

    showWindow(tester);
    bool? isHiddenInFrame;
    await tester.pumpWidget(
      Builder(
        builder: (_) {
          isHiddenInFrame = window.isHidden;
          return const SizedBox();
        },
      ),
    );
    expect(isHiddenInFrame, isTrue);
    expect(window.isHidden, isFalse);
    expect(told, ['hidden']);
  });

  testWidgets('a window that is hidden again before its first frame goes on '
      'being hidden', (tester) async {
    final window = _follow([]);
    hideWindow(tester);
    showWindow(tester);
    hideWindow(tester);

    await tester.pumpWidget(const SizedBox());

    expect(window.isHidden, isTrue);
  });

  testWidgets('it knows a window that was already hidden', (tester) async {
    hideWindow(tester);

    expect(_follow([]).isHidden, isTrue);
  });
}
