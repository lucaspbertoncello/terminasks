import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// `SPI_GETCLIENTAREAANIMATION`, the "animation effects" of the settings.
const int _getClientAreaAnimation = 0x1042;

/// `SystemParametersInfoW`: a `BOOL` that says whether it answered, and the
/// answer, here another `BOOL`, in the place it is given.
typedef _AskNative = Int32 Function(Uint32, Uint32, Pointer<Void>, Uint32);
typedef _Ask = int Function(int, int, Pointer<Void>, int);

/// Whether Windows shows animations, as the person chose in its settings, or
/// null when it does not answer. Only Windows has what it calls.
bool? readWindowsAnimations() {
  final ask = DynamicLibrary.open('user32.dll')
      .lookupFunction<_AskNative, _Ask>('SystemParametersInfoW');
  final isAnimated = calloc<Int32>();
  try {
    final hasAnswered = ask(_getClientAreaAnimation, 0, isAnimated.cast(), 0);
    return hasAnswered == 0 ? null : isAnimated.value != 0;
  } finally {
    calloc.free(isAnimated);
  }
}
