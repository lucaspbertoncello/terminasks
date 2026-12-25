import 'package:flutter/widgets.dart';

/// Writes in a field what changed outside of it.
extension ShowText on TextEditingController {
  /// Puts [shown] in the field, with the cursor at its end. When it is already
  /// there, the cursor and the selection stay.
  void show(String shown) {
    if (shown == text) {
      return;
    }
    value = TextEditingValue(
      text: shown,
      selection: TextSelection.collapsed(offset: shown.length),
    );
  }
}
