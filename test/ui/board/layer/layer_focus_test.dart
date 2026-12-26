import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/focus/card_focus_node.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';

/// The scope of the app with [children] inside.
Future<FocusScopeNode> _pumpFrame(
  WidgetTester tester,
  List<Widget> children,
) async {
  final frame = FocusScopeNode();
  addTearDown(frame.dispose);
  await tester.pumpWidget(_frameOf(frame, children));
  return frame;
}

Widget _frameOf(FocusScopeNode frame, List<Widget> children) {
  return FocusScope(
    node: frame,
    autofocus: true,
    child: Column(textDirection: TextDirection.ltr, children: children),
  );
}

FocusNode _node() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

Widget _holder(FocusNode node) {
  return Focus(focusNode: node, child: const SizedBox(width: 10, height: 10));
}

FocusNode? get _focused => FocusManager.instance.primaryFocus;

void main() {
  testWidgets('what lets the focus go gives it to the app, not to who had it '
      'before', (tester) async {
    final (before, now) = (_node(), _node());
    final frame = await _pumpFrame(tester, [_holder(before), _holder(now)]);
    before.requestFocus();
    await tester.pump();
    now.requestFocus();
    await tester.pump();

    releaseFocus(frame);
    await tester.pump();
    expect(_focused, frame);

    // Nor does it come back when what had it leaves the screen.
    await tester.pumpWidget(_frameOf(frame, [_holder(before)]));
    await tester.pump();
    expect(_focused, frame);
  });

  testWidgets('from inside the scopes of a dialog, it goes to the app too', (
    tester,
  ) async {
    final field = _node();
    final frame = await _pumpFrame(tester, [
      FocusScope(child: FocusScope(child: _holder(field))),
    ]);
    field.requestFocus();
    await tester.pump();

    releaseFocus(frame);
    await tester.pump();

    expect(_focused, frame);
  });

  testWidgets('a focus that the app has, or that is outside of it, stays', (
    tester,
  ) async {
    final outside = _node();
    final frame = FocusScopeNode();
    addTearDown(frame.dispose);
    await tester.pumpWidget(
      Column(
        textDirection: TextDirection.ltr,
        children: [
          _holder(outside),
          _frameOf(frame, const [SizedBox()]),
        ],
      ),
    );
    await tester.pump();
    releaseFocus(frame);
    await tester.pump();
    expect(_focused, frame);

    outside.requestFocus();
    await tester.pump();
    releaseFocus(frame);
    await tester.pump();
    expect(_focused, outside);
  });

  testWidgets('the focus is in what is around it, and in nothing else', (
    tester,
  ) async {
    final (inside, outside) = (_node(), _node());
    await _pumpFrame(tester, [
      Center(child: _holder(inside)),
      _holder(outside),
    ]);
    expect(isFocusIn<Center>(), isFalse);

    inside.requestFocus();
    await tester.pump();
    expect(isFocusIn<Center>(), isTrue);

    outside.requestFocus();
    await tester.pump();
    expect(isFocusIn<Center>(), isFalse);
  });

  testWidgets('a control that is on the screen takes the focus', (
    tester,
  ) async {
    final control = _node();
    await _pumpFrame(tester, [_holder(control)]);

    giveFocus(control);
    await tester.pump();

    expect(control.hasPrimaryFocus, isTrue);
  });

  testWidgets('a card takes it quietly', (tester) async {
    final card = CardFocusNode();
    addTearDown(card.dispose);
    await _pumpFrame(tester, [_holder(card)]);

    giveFocus(card);
    await tester.pump();

    expect(card.hasPrimaryFocus, isTrue);
    expect(card.isQuiet, isTrue);
  });

  testWidgets('one that left the screen does not take it, nor when it comes '
      'back', (tester) async {
    final control = _node();
    final frame = await _pumpFrame(tester, [_holder(control)]);
    await tester.pumpWidget(_frameOf(frame, const []));

    giveFocus(control);
    await tester.pump();
    expect(_focused, frame);

    await tester.pumpWidget(_frameOf(frame, [_holder(control)]));
    await tester.pump();
    expect(_focused, frame);
  });
}
