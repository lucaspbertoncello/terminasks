import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';
import 'package:terminasks/ui/board/layer/line_focuses.dart';

import '../../../support/pump/pump_themed.dart';

final class _Line extends LineFocus {
  final FocusNode heir = FocusNode();

  @override
  void dispose() {
    super.dispose();
    heir.dispose();
  }
}

final class _Focuses extends LineFocuses<_Line> {
  _Focuses() : super(_Line.new);

  final FocusNode none = FocusNode();

  @override
  FocusNode heirNode(_Line line) => line.heir;

  @override
  FocusNode get emptyNode => none;

  @override
  void dispose() {
    super.dispose();
    none.dispose();
  }
}

void main() {
  late _Focuses focuses;

  /// Shows a line for each of [ids], with the focus on the one of [focused].
  Future<void> pump(
    WidgetTester tester,
    List<String> ids, {
    required String focused,
  }) async {
    focuses = _Focuses();
    addTearDown(focuses.dispose);
    await pumpThemed(
      tester,
      Column(
        children: [
          Focus(focusNode: focuses.none, child: const SizedBox()),
          for (final id in ids)
            Focus(
              focusNode: focuses.of(id).line,
              canRequestFocus: false,
              child: Focus(
                focusNode: focuses.of(id).heir,
                child: const SizedBox(),
              ),
            ),
        ],
      ),
    );
    focuses.of(focused).heir.requestFocus();
    await tester.pump();
  }

  testWidgets('the focus of a line that leaves goes to the next one, and the '
      'question that stays is kept', (tester) async {
    await pump(tester, ['a', 'b', 'c'], focused: 'b');

    final question = focuses.followLines(
      before: ['a', 'b', 'c'],
      left: ['a', 'c'],
      asked: 'c',
    );
    await tester.pump();

    expect(question, 'c');
    expect(focuses.of('c').heir.hasPrimaryFocus, isTrue);
  });

  testWidgets('with no line left, it goes to the node of none, and the '
      'question of a line that leaves is let go', (tester) async {
    await pump(tester, ['a'], focused: 'a');

    final question = focuses.followLines(
      before: ['a'],
      left: const [],
      asked: 'a',
    );
    await tester.pump();

    expect(question, isNull);
    expect(focuses.none.hasPrimaryFocus, isTrue);
  });

  testWidgets('who inherits from the last line is the one before', (
    tester,
  ) async {
    await pump(tester, ['a', 'b'], focused: 'a');

    final heir = focuses.heirOf('b', before: ['a', 'b'], left: ['a', 'b']);

    expect(heir, focuses.of('a').heir);
  });
}
