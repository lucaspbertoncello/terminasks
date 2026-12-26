import 'package:flutter/widgets.dart';

/// The task of the card with the focus, in it or in one of its buttons.
String focusedCard() {
  String? id;
  FocusManager.instance.primaryFocus!.context!.visitAncestorElements((at) {
    if (at.widget.key case ValueKey<String>(:final value)
        when value.startsWith('card:')) {
      id = value.substring('card:'.length);
    }
    return id == null;
  });
  return id!;
}
