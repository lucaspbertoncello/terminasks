import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart' show windowManager;

const MethodChannel _channel = MethodChannel('window_manager');

/// Puts [answer] in the place of the native side of the window library, until
/// the test ends.
void answerWindowCalls(Future<Object?> Function(MethodCall call) answer) {
  _messenger.setMockMethodCallHandler(_channel, answer);
  addTearDown(() {
    _messenger.setMockMethodCallHandler(_channel, null);
    // Each window that was opened would hear the events of the next tests.
    windowManager.listeners.forEach(windowManager.removeListener);
  });
}

/// Sends the event called [name], as the native side does.
Future<void> emitWindowEvent(String name) {
  return _messenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(MethodCall('onEvent', {'eventName': name})),
    null,
  );
}

TestDefaultBinaryMessenger get _messenger {
  return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
}
