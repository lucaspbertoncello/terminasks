import 'package:flutter/widgets.dart';

/// The focus of one line of a panel, and of the things in it, which each panel
/// adds.
base class LineFocus {
  /// What holds all that is in the line, and takes no focus.
  final FocusNode line = FocusNode();

  /// Lets them go.
  @mustCallSuper
  void dispose() => line.dispose();
}
