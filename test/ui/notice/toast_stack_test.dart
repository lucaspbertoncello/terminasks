import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';

import '../../support/pump/pump_toasts.dart';

const Toast _created = (id: 1, text: 'tarefa criada');
const Toast _done = (id: 2, text: 'tarefa concluída');
const Toast _deleted = (id: 3, text: 'tarefa excluída');

void main() {
  testWidgets(
    'the newest is at the bottom, 48 px from the foot, and the others '
    'are 8 px apart, all in the middle',
    (tester) async {
      await pumpToasts(tester, const [_created, _done, _deleted]);
      await tester.pumpAndSettle();

      final [created, done, deleted] = [
        for (final toast in const [_created, _done, _deleted])
          tester.getRect(toastOf(toast.text)),
      ];
      expect(deleted.bottom, 1080 - 48);
      expect(deleted.top - done.bottom, 8);
      expect(done.top - created.bottom, 8);
      for (final toast in [created, done, deleted]) {
        expect(toast.center.dx, closeTo(960, 0.5));
      }
    },
  );

  testWidgets('two with the same text are two', (tester) async {
    await pumpToasts(tester, const [
      (id: 1, text: 'tarefa criada'),
      (id: 2, text: 'tarefa criada'),
    ]);

    expect(shownToasts, findsNWidgets(2));
  });

  testWidgets('one wider than the window breaks its text and stays 16 px from '
      'each side', (tester) async {
    final long = (id: 1, text: 'tarefa muito comprida ' * 12);
    await pumpToasts(tester, [long], physicalSize: const Size(980, 640));
    await tester.pumpAndSettle();

    final toast = tester.getRect(shownToasts);
    expect(toast.left, greaterThanOrEqualTo(16));
    expect(toast.right, lessThanOrEqualTo(964));
    expect(toast.height, greaterThan(34));
    expect(toast.bottom, 640 - 48);
  });

  testWidgets('it comes from 10 px below, smaller and transparent, in 280 ms', (
    tester,
  ) async {
    await pumpToasts(tester, const [_created]);
    final first = tester.getRect(shownToasts);
    expect(first.center.dy, closeTo(1080 - 48 - 17 + 10, 0.01));
    expect(first.height, closeTo(34 * 0.98, 0.01));
    expect(_opacityOf(tester, _created), 0);

    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getRect(shownToasts).bottom, inExclusiveRange(1032, 1042));
    expect(_opacityOf(tester, _created), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getRect(shownToasts).bottom, 1032);
    expect(tester.getRect(shownToasts).height, 34);
    expect(_opacityOf(tester, _created), 1);
  });

  testWidgets('one that left the list goes 6 px down in 220 ms, and only then '
      'gives its place', (tester) async {
    await pumpToasts(tester, const [_created, _done]);
    await tester.pumpAndSettle();
    final created = tester.getRect(toastOf(_created.text));

    await pumpToasts(tester, const [_created]);
    await tester.pump(const Duration(milliseconds: 110));
    final onTheWay = tester.getRect(toastOf(_done.text));
    expect(onTheWay.bottom, inExclusiveRange(1032, 1038));
    expect(onTheWay.height, 34);
    expect(_opacityOf(tester, _done), inExclusiveRange(0, 1));
    expect(tester.getRect(toastOf(_created.text)), created);

    await tester.pump(const Duration(milliseconds: 109));
    expect(toastOf(_done.text), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump();
    expect(toastOf(_done.text), findsNothing);
    expect(tester.getRect(toastOf(_created.text)).bottom, 1032);
  });

  testWidgets('one can leave before it finished to come', (tester) async {
    await pumpToasts(tester, const [_created]);
    await tester.pump(const Duration(milliseconds: 100));

    await pumpToasts(tester, const []);
    await tester.pumpAndSettle();

    expect(shownToasts, findsNothing);
  });

  testWidgets('one that comes while another leaves goes below it', (
    tester,
  ) async {
    await pumpToasts(tester, const [_created]);
    await tester.pumpAndSettle();

    await pumpToasts(tester, const [_done]);
    expect(shownToasts, findsNWidgets(2));
    expect(
      tester.getCenter(toastOf(_done.text)).dy,
      greaterThan(tester.getCenter(toastOf(_created.text)).dy),
    );

    await tester.pumpAndSettle();
    expect(find.text(_created.text), findsNothing);
    expect(find.text(_done.text), findsOneWidget);
  });

  testWidgets('with reduced motion it comes and leaves at once', (
    tester,
  ) async {
    await pumpToasts(tester, const [_created, _done], isMotionReduced: true);
    expect(tester.getRect(toastOf(_done.text)).bottom, 1032);
    expect(_opacityOf(tester, _done), 1);

    await pumpToasts(tester, const [_created], isMotionReduced: true);
    expect(find.text(_done.text), findsNothing);
    expect(tester.getRect(toastOf(_created.text)).bottom, 1032);
  });

  testWidgets('it does not hold the clicks of what is behind', (tester) async {
    var presses = 0;
    await pumpToasts(tester, const [_created], onGround: () => presses++);
    await tester.pumpAndSettle();

    await tester.tapAt(
      tester.getCenter(shownToasts),
      kind: PointerDeviceKind.mouse,
    );

    expect(presses, 1);
  });
}

double _opacityOf(WidgetTester tester, Toast toast) {
  final opacity = find.ancestor(
    of: toastOf(toast.text),
    matching: find.byType(Opacity),
  );
  return tester.widget<Opacity>(opacity.first).opacity;
}
