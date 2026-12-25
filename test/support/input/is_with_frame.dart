import 'package:flutter/widgets.dart';

/// Whether the focus is with the app itself, on nothing that is seen.
bool isWithFrame() => FocusManager.instance.primaryFocus is FocusScopeNode;
