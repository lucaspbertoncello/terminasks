import 'package:flutter/widgets.dart';

/// Whether the window is hidden, as when the person minimized it: nobody would
/// see what is shown now.
bool isWindowHidden() =>
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.hidden;
