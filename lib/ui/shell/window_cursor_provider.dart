import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The mouse cursor of the whole window, over what each part asks for. Null
/// when each part has its own.
final NotifierProvider<WindowCursorNotifier, MouseCursor?>
windowCursorProvider = NotifierProvider(WindowCursorNotifier.new);

/// Holds the cursor of a drag, wherever the mouse goes.
class WindowCursorNotifier extends Notifier<MouseCursor?> {
  @override
  MouseCursor? build() => null;

  /// The mouse has [cursor] everywhere from now on.
  void hold(MouseCursor cursor) => state = cursor;

  /// Each part has its own cursor again. It does nothing when the app is gone.
  void release() {
    if (ref.mounted) {
      state = null;
    }
  }
}
