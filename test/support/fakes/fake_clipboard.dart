import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The clipboard of the system, until the test ends.
final class FakeClipboard {
  /// Takes the place of the clipboard, with [text] on it.
  FakeClipboard(WidgetTester tester, [this.text]) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, _answer);
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  /// What is on it.
  String? text;

  /// What it waits for before it says what is on it.
  Future<void>? delay;

  /// Whether another program holds it, and nobody can read it nor write on it.
  bool isHeld = false;

  Future<Object?> _answer(MethodCall call) async {
    switch (call.method) {
      case 'Clipboard.setData' || 'Clipboard.getData' when isHeld:
        throw PlatformException(code: 'Clipboard error');
      case 'Clipboard.setData':
        text = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      case 'Clipboard.getData':
        await delay;
        return text == null ? null : {'text': text};
      case 'Clipboard.hasStrings':
        return {'value': text?.isNotEmpty ?? false};
    }
    return null;
  }
}
