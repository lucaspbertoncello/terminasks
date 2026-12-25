import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/view_switcher.dart';

import 'pump_themed.dart';

/// A view switcher on the screen: the view it shows, which a test may change,
/// and the views it asked for, in order.
typedef ShownViewSwitcher = ({
  ValueNotifier<AppView> shown,
  List<AppView> asks,
});

/// The option of [view] on the switcher.
Finder viewOption(AppView view) => find.byKey(ValueKey('view:${view.code}'));

/// The marker behind the option of the view that is shown.
final Finder viewMarker = find.byKey(const ValueKey('indicator'));

/// Shows the switcher alone at the corner of the screen. It only asks: what it
/// shows changes when the test changes it.
Future<ShownViewSwitcher> pumpViewSwitcher(
  WidgetTester tester, {
  AppView shown = AppView.board,
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) async {
  final switcher = (shown: ValueNotifier(shown), asks: <AppView>[]);
  addTearDown(switcher.shown.dispose);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: ValueListenableBuilder(
        valueListenable: switcher.shown,
        builder: (_, view, _) =>
            ViewSwitcher(shown: view, onShow: switcher.asks.add),
      ),
    ),
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
  return switcher;
}
