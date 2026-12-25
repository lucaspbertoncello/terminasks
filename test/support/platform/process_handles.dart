import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart' show GetCurrentProcess;

/// Not in `win32`: how many handles a process has open.
final int Function(Pointer process, Pointer<Uint32> count) _handleCount =
    DynamicLibrary.open('kernel32.dll').lookupFunction<
      Int32 Function(Pointer, Pointer<Uint32>),
      int Function(Pointer, Pointer<Uint32>)
    >('GetProcessHandleCount');

/// How many things of Windows this program holds open now. Only on Windows.
int processHandles() {
  return using((arena) {
    final count = arena<Uint32>();
    if (_handleCount(GetCurrentProcess(), count) == 0) {
      throw StateError('Windows did not count the handles');
    }
    return count.value;
  });
}
