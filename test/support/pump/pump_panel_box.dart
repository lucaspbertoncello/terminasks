import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';

import '../scroll/scroll_in.dart';
import 'pump_themed.dart';

/// The box that [pumpPanelBox] shows.
final Finder shownPanelBox = find.byKey(const ValueKey('box'));

/// What it scrolls by.
ScrollPosition panelBoxScroll(WidgetTester tester) =>
    scrollIn(tester, shownPanelBox);

/// Shows a window 400 px high with a box of 2000 px in it, which starts with
/// [first], and gives back the keys that it leaves for who is around.
Future<List<LogicalKeyboardKey>> pumpPanelBox(
  WidgetTester tester, {
  Widget? first,
  FocusNode? focusNode,
}) async {
  final left = <LogicalKeyboardKey>[];
  await pumpThemed(
    tester,
    HearKeys(
      onKey: (event) {
        if (event is! KeyUpEvent) {
          left.add(event.logicalKey);
        }
        return KeyEventResult.ignored;
      },
      child: PanelBox(
        boxKey: const ValueKey('box'),
        title: 'atalhos',
        width: 700,
        focusNode: focusNode,
        child: Column(children: [?first, const SizedBox(height: 2000)]),
      ),
    ),
    physicalSize: const Size(1000, 400),
  );
  await tester.pump();
  return left;
}

/// A button to put in the box, which has [focusNode].
Widget panelBoxButton(VoidCallback onPressed, {required FocusNode focusNode}) {
  return Pressable(
    focusNode: focusNode,
    onPressed: onPressed,
    semanticLabel: 'editar',
    builder: (_, _) => const SizedBox(width: 60, height: 24),
  );
}

/// A focus that goes away with the test.
FocusNode testFocus() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}
