import 'package:flutter/rendering.dart';

/// The cursor that the mouse of [addMouse] has where it is.
MouseCursor? cursorOfMouse() {
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}
