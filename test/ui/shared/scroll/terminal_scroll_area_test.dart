import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_scroll_area.dart';
import '../../../support/pump/pump_themed.dart';

void main() {
  for (final axis in Axis.values) {
    final isVertical = axis == Axis.vertical;

    testWidgets('what fits has the whole room and no bar, along '
        '${axis.name}', (tester) async {
      await pumpScrollArea(tester, length: 200, axis: axis);

      expect(tester.getRect(scrolledContent), scrollAreaAt);
      expect(tester.getSize(scrollbarOf).isEmpty, isTrue);
      final photo = await capturePixels(tester);
      expect({
        for (var x = 0; x < photo.width; x++) ...photo.column(x),
      }, hasLength(1));
    }, variant: onWindows);

    testWidgets('what does not fit leaves 11 px for the bar, along '
        '${axis.name}', (tester) async {
      await pumpScrollArea(tester, length: 201, axis: axis);

      expect(
        tester.getRect(scrolledContent),
        isVertical
            ? const Rect.fromLTWH(40, 20, 189, 201)
            : const Rect.fromLTWH(40, 20, 201, 189),
      );
      expect(
        tester.getRect(scrollbarOf),
        isVertical
            ? const Rect.fromLTWH(229, 20, 11, 200)
            : const Rect.fromLTWH(40, 209, 200, 11),
      );
      expect(find.byType(RawScrollbar), findsNothing);
    }, variant: onWindows);
  }

  testWidgets('the bar comes and goes in the frame in which the content '
      'changes', (tester) async {
    await pumpScrollArea(tester, length: 100);

    // One pump each.
    await pumpScrollArea(tester, length: 400);
    expect(tester.getSize(scrolledContent).width, 189);
    expect(await _blockEnds(tester), (23, 116));

    await pumpScrollArea(tester, length: 800);
    expect(await _blockEnds(tester), (23, 66));

    await pumpScrollArea(tester, length: 100);
    expect(tester.getSize(scrolledContent).width, 200);
    expect(await _blockEnds(tester), null);
  });

  testWidgets('the content keeps its state when the bar appears', (
    tester,
  ) async {
    await pumpScrollArea(tester, length: 100, content: const _Named());
    final state = tester.state(find.byType(_Named));

    await pumpScrollArea(tester, length: 400, content: const _Named());

    expect(tester.state(find.byType(_Named)), same(state));
  });

  testWidgets('the padding scrolls with the content', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpThemed(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 200,
          height: 200,
          child: TerminalScrollArea(
            padding: const EdgeInsets.fromLTRB(3, 4, 8, 6),
            controller: controller,
            child: const SizedBox(key: ValueKey('padded'), height: 300),
          ),
        ),
      ),
    );
    final content = find.byKey(const ValueKey('padded'));
    expect(tester.getRect(content), const Rect.fromLTWH(3, 4, 178, 300));

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();

    expect(tester.getRect(content).bottom, 194);
  });

  testWidgets('where its length is free, it is as long as the content, up to '
      'the end of the room', (tester) async {
    Future<Size> sizeWith(double length) async {
      await pumpThemed(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200, maxHeight: 200),
            child: TerminalScrollArea(child: SizedBox(height: length)),
          ),
        ),
      );
      return tester.getSize(find.byType(TerminalScrollArea));
    }

    expect(await sizeWith(120), const Size(200, 120));
    expect(await sizeWith(500), const Size(200, 200));
  });
}

/// The first and the last row of the block of the bar, or null without a bar.
Future<(int, int)?> _blockEnds(WidgetTester tester) async {
  // Beside the rail, only the block is painted.
  final column = (await capturePixels(tester)).column(233);
  final rows = [
    for (final (row, color) in column.indexed)
      if (color != column.first) row,
  ];
  return rows.isEmpty ? null : (rows.first, rows.last);
}

class _Named extends StatefulWidget {
  const _Named();

  @override
  State<_Named> createState() => _NamedState();
}

class _NamedState extends State<_Named> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
