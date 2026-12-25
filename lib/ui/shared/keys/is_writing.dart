import 'package:flutter/widgets.dart';

/// Whether the focus is in a text field, where every key is text.
bool isWriting() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused?.findAncestorWidgetOfExactType<EditableText>() != null;
}
