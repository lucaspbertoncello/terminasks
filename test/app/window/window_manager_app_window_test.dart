import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/window/window_manager_app_window.dart';
import 'package:terminasks/ui/window/app_window.dart';

const MethodChannel _channel = MethodChannel('window_manager');

void main() {
  late List<MethodCall> calls;
  late bool isNativeMaximized;

  setUp(() {
    calls = [];
    isNativeMaximized = false;
    _messenger.setMockMethodCallHandler(_channel, (call) async {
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

  tearDown(() => _messenger.setMockMethodCallHandler(_channel, null));

  // On Windows, the borders that nobody sees are part of the least size.
  for (final (platform, width, height) in [
    (TargetPlatform.windows, 996, 649),
    (TargetPlatform.linux, 980, 640),
    (TargetPlatform.macOS, 980, 640),
  ]) {
    test('opening hides the bar of the system and sets the least size, on '
        '${platform.name}', () async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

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
      ]);
    });
  }

  test('it follows the window being maximized and restored', () async {
    final window = await WindowManagerAppWindow.open();
    final seen = <bool>[];
    window.isMaximized.addListener(() => seen.add(window.isMaximized.value));
    expect(window.isMaximized.value, isFalse);

    await _emit('maximize');
    expect(window.isMaximized.value, isTrue);

    // Back from minimized, still maximized.
    await _emit('minimize');
    await _emit('restore');
    expect(window.isMaximized.value, isTrue);

    await _emit('unmaximize');
    expect(window.isMaximized.value, isFalse);

    await _emit('restore');
    expect(seen, [true, false]);
  });

  test('it hears a window maximized as soon as it starts to open', () async {
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      // The first thing the opening asks.
      if (call.method == 'ensureInitialized') {
        await _emit('maximize');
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

TestDefaultBinaryMessenger get _messenger {
  return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
}

/// Sends the event called [name], as the native side does.
Future<void> _emit(String name) {
  return _messenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(MethodCall('onEvent', {'eventName': name})),
    null,
  );
}
