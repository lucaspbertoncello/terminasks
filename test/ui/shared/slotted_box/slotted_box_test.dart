import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/slotted_box/slotted_box.dart';

import '../../../support/pump/pump_themed.dart';

const Size _childSize = Size(20, 10);
const Offset _corner = Offset(100, 50);

// Where the box puts each child, in the order of the slots.
const List<Offset> _places = [Offset(5, 7), Offset(60, 30)];

/// A box with a child in each of two slots.
class _TestBox extends SlottedMultiChildRenderObjectWidget<int, RenderBox> {
  const _TestBox();

  @override
  Iterable<int> get slots => const [0, 1];

  @override
  Widget childForSlot(int slot) {
    return ColoredBox(key: ValueKey(slot), color: const Color(0xFFFFFFFF));
  }

  @override
  SlottedContainerRenderObjectMixin<int, RenderBox> createRenderObject(
    BuildContext context,
  ) => _RenderTestBox();
}

class _RenderTestBox extends RenderBox
    with SlottedContainerRenderObjectMixin<int, RenderBox>, SlottedBox<int> {
  @override
  void performLayout() {
    size = constraints.biggest;
    for (final (slot, place) in _places.indexed) {
      final child = childForSlot(slot)
        ?..layout(BoxConstraints.tight(_childSize));
      if (child?.parentData case final BoxParentData data) {
        data.offset = place;
      }
    }
  }
}

Future<void> _pump(WidgetTester tester) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(left: _corner.dx, top: _corner.dy),
        child: const SizedBox(width: 200, height: 100, child: _TestBox()),
      ),
    ),
  );
}

void main() {
  testWidgets('each child is painted where the box put it', (tester) async {
    await _pump(tester);

    final [first, second] = _places;
    expect(
      find.byType(_TestBox),
      paints
        ..rect(rect: first & _childSize)
        ..rect(rect: second & _childSize),
    );
    for (final (slot, place) in _places.indexed) {
      expect(tester.getTopLeft(find.byKey(ValueKey(slot))), _corner + place);
    }
  });

  testWidgets('a press reaches the child that is there, and none where there '
      'is none', (tester) async {
    await _pump(tester);
    final children = [
      for (final slot in [0, 1])
        tester.renderObject(find.byKey(ValueKey(slot))),
    ];
    List<int> hitAt(Offset place) {
      final path = tester.hitTestOnBinding(place).path;
      return [
        for (final entry in path)
          if (children.contains(entry.target))
            children.indexWhere((child) => child == entry.target),
      ];
    }

    for (final (slot, place) in _places.indexed) {
      final rect = (_corner + place) & _childSize;
      expect(hitAt(rect.topLeft), [slot]);
      expect(hitAt(rect.bottomRight - const Offset(1, 1)), [slot]);
      expect(hitAt(rect.topLeft - const Offset(1, 1)), isEmpty);
    }
  });
}
