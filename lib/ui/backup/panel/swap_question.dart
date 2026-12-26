import 'dart:async';

import 'package:terminasks/ui/shared/pressable/double_click_time.dart';

/// The question that `restaurar` opens in its place. Only one is open at a time.
///
/// The second click of two falls on one of its answers: while it may still
/// come, they do not count.
final class SwapQuestion {
  // Runs in the first instant of the question.
  Timer? _opening;
  String? _copy;

  /// The file name of the copy it is about; null when none is open.
  String? get copy => _copy;

  /// Whether `trocar` and `manter` already count.
  bool get takesAnswers => !(_opening?.isActive ?? false);

  /// Opens the one of [copy], in the place of any other.
  void open(String copy) {
    _copy = copy;
    _opening?.cancel();
    _opening = Timer(doubleClickTime, () {});
  }

  /// Closes it.
  void close() => _copy = null;

  /// Lets go of the time that runs.
  void dispose() => _opening?.cancel();
}
