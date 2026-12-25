import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/window/window_manager_app_window.dart';
import 'package:terminasks/ui/window/app_window.dart';

import '../../support/platform/run_on.dart';
import '../../support/platform/window_channel.dart';

void main() {
  late List<MethodCall> calls;
  late bool isNativeMaximized;

  setUp(() {
    calls = [];
    isNativeMaximized = false;
    answerWindowCalls((call) async {
      // On Windows the library asks this by itself before a drag.
      if (call.method == 'isFullScreen') {
        return false;
      }
      if (call.method == 'isMaximized') {
        return isNativeMaximized;
      }
      calls.add(call);
      return true;
    });
  });

  // On Windows, the borders that nobody sees are part of the least size.
  for (final (platform, width, height) in [
    (TargetPlatform.windows, 996, 649),
    (TargetPlatform.linux, 980, 640),
    (TargetPlatform.macOS, 980, 640),
  ]) {
    test('opening hides the bar of the system and sets the least size, on '
        '${platform.name}', () async {
      runOn(platform);

      await WindowManagerAppWindow.open();

      // Nothing here shows, moves or sizes the window: the native code does.
      expect(calls, [
        isMethodCall('ensureInitialized', arguments: null),
        isMethodCall(
          'setTitleBarStyle',
          arguments: {
            'titleBarStyle': 'hidden',
            'windowButtonVisibility': true,
          },
        ),
        isA<MethodCall>()
            .having((call) => call.method, 'method', 'setMinimumSize')
            .having(
              (call) => call.arguments,
              'arguments',
              allOf(
                containsPair('width', width),
                containsPair('height', height),
              ),
            ),
        // Only there does the library keep Flutter from asking the app.
        if (platform == TargetPlatform.linux)
          isMethodCall('setPreventClose', arguments: {'isPreventClose': true}),
      ]);
    });
  }

  test('it follows the window being maximized and restored', () async {
    final window = await WindowManagerAppWindow.open();
    final seen = <bool>[];
    window.isMaximized.addListener(() => seen.add(window.isMaximized.value));
    expect(window.isMaximized.value, isFalse);

    await emitWindowEvent('maximize');
    expect(window.isMaximized.value, isTrue);

    // Back from minimized, still maximized.
    await emitWindowEvent('minimize');
    await emitWindowEvent('restore');
    expect(window.isMaximized.value, isTrue);

    await emitWindowEvent('unmaximize');
    expect(window.isMaximized.value, isFalse);

    await emitWindowEvent('restore');
    expect(seen, [true, false]);
  });

  test('it hears a window maximized as soon as it starts to open', () async {
    answerWindowCalls((call) async {
      // The first thing the opening asks.
      if (call.method == 'ensureInitialized') {
        await emitWindowEvent('maximize');
      }
      return true;
    });

    final window = await WindowManagerAppWindow.open();

    expect(window.isMaximized.value, isTrue);
  });

  test('each edge is sent by its own name', () async {
    final window = await WindowManagerAppWindow.open();

    for (final edge in WindowEdge.values) {
      calls.clear();
      await window.startResizing(edge);

      expect(calls.single.method, 'startResizing');
      expect(calls.single.arguments, containsPair('resizeEdge', edge.name));
    }
  });

  test('toggling maximizes a window or undoes it', () async {
    final window = await WindowManagerAppWindow.open();

    calls.clear();
    await window.toggleMaximized();
    expect(calls.single.method, 'maximize');
    expect(calls.single.arguments, {'vertically': false});

    calls.clear();
    isNativeMaximized = true;
    await window.toggleMaximized();
    expect(calls.single.method, 'unmaximize');
  });

  test('dragging, minimizing and closing reach the window', () async {
    final window = await WindowManagerAppWindow.open();
    calls.clear();

    await window.startDragging();
    await window.minimize();
    await window.close();

    expect(
      [for (final call in calls) call.method],
      ['startDragging', 'minimize', 'close'],
    );
  });
}
