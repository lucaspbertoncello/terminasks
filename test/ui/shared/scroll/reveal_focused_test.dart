import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/reveal_focused.dart';

import '../../../support/pump/pump_themed.dart';

const double _line = 40;

/// Ten lines of 40 px in a room of 100, each one with a focus, and one focus
/// out of the list.
class _Lines {
  final List<FocusNode> nodes = [
    for (var index = 0; index < 10; index++) FocusNode(),
  ];
  final FocusNode outside = FocusNode();
  final ScrollController controller = ScrollController();

  /// Who was asked about, and whether a key took the focus there.
  final List<bool> asked = [];

  bool isLent = false;

  Future<void> pump(WidgetTester tester, {bool scrolls = true}) {
    addTearDown(() {
      for (final node in [...nodes, outside]) {
        node.dispose();
      }
      controller.dispose();
    });
    return pumpThemed(
      tester,
      Column(
        children: [
          Focus(focusNode: outside, child: const SizedBox.square(dimension: 8)),
          SizedBox(
            width: 100,
            height: 100,
            child: RevealFocused(
              isLent: () => isLent,
              margin: const EdgeInsets.all(4),
              placeOf: (focus, path, {required isByKey}) {
                asked.add(isByKey);
                return scrolls ? path.first : null;
              },
              child: SingleChildScrollView(
                controller: controller,
                child: Column(
                  children: [
                    for (final node in nodes)
                      Focus(
                        focusNode: node,
                        child: const SizedBox(width: 100, height: _line),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _focus(WidgetTester tester, FocusNode node) async {
  node.requestFocus();
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('what takes the focus inside is seen, with its margin', (
    tester,
  ) async {
    final lines = _Lines();
    await lines.pump(tester);

    await _focus(tester, lines.nodes[5]);

    // The foot of the sixth line and 4 px, in a room of 100.
    expect(lines.controller.offset, 6 * _line + 4 - 100);
    expect(lines.asked, hasLength(1));
  });

  testWidgets('who uses it may say that nothing is to be shown', (
    tester,
  ) async {
    final lines = _Lines();
    await lines.pump(tester, scrolls: false);

    await _focus(tester, lines.nodes[5]);

    expect(lines.controller.offset, 0);
  });

  testWidgets('a focus out of it asks nothing', (tester) async {
    final lines = _Lines();
    await lines.pump(tester);

    await _focus(tester, lines.outside);

    expect(lines.asked, isEmpty);
  });

  testWidgets('the root, which has the focus while the window does not, gives '
      'it back without a scroll', (tester) async {
    final lines = _Lines();
    await lines.pump(tester);
    await _focus(tester, lines.nodes[5]);
    lines.controller.jumpTo(0);

    await _focus(tester, FocusManager.instance.rootScope);
    await _focus(tester, lines.nodes[5]);

    expect(lines.controller.offset, 0);
    expect(lines.asked, hasLength(1));
  });

  testWidgets('a focus that is only lent is not remembered', (tester) async {
    final lines = _Lines();
    await lines.pump(tester);
    await _focus(tester, lines.nodes[5]);
    lines.controller.jumpTo(0);

    lines.isLent = true;
    await _focus(tester, lines.outside);
    lines.isLent = false;
    await _focus(tester, lines.nodes[5]);

    expect(lines.controller.offset, 0);

    await _focus(tester, lines.nodes[6]);

    expect(lines.controller.offset, 7 * _line + 4 - 100);
  });
}
