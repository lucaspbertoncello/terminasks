import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/window/app_window.dart';
import 'package:terminasks/ui/window/app_window_provider.dart';

import '../pump/pump_themed.dart';

/// A window that does nothing but write down, in [calls], what it was asked.
final class FakeAppWindow implements AppWindow {
  /// What the window was asked, in order: the name of the method and, for a
  /// resize, the edge.
  final List<String> calls = [];

  @override
  final ValueNotifier<bool> isMaximized = ValueNotifier(false);

  @override
  Future<void> startDragging() async => calls.add('startDragging');

  @override
  Future<void> startResizing(WindowEdge edge) async {
    calls.add('startResizing ${edge.name}');
  }

  @override
  Future<void> minimize() async => calls.add('minimize');

  @override
  Future<void> toggleMaximized() async => calls.add('toggleMaximized');

  @override
  Future<void> close() async => calls.add('close');
}

/// Shows [child] at the top left of a screen of 1920 x 1080 physical pixels,
/// in the returned window.
Future<FakeAppWindow> pumpInWindow(
  WidgetTester tester,
  Widget child, {
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) async {
  final window = FakeAppWindow();
  await pumpThemed(
    tester,
    ProviderScope(
      overrides: [appWindowProvider.overrideWithValue(window)],
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
  return window;
}
