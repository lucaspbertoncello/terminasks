import 'package:flutter/widgets.dart';

/// Whether the focus is on something that Space presses: a button or an option,
/// and not a link.
bool isOnButton() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null && Actions.maybeFind<ActivateIntent>(focused) != null;
}
