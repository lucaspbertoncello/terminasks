import 'package:flutter/widgets.dart';

/// The focus of each thing of one line of the categories that the panel may
/// send it to, and of the line. The colors keep their own, as radio buttons.
final class CategoryRowFocus {
  /// What holds all that is in the line, and takes no focus.
  final FocusNode line = FocusNode();

  /// The focus of the field with the name.
  final FocusNode name = FocusNode();

  /// The focus of `excluir`, before the question.
  final FocusNode delete = FocusNode();

  /// The focus of `manter`, in the question.
  final FocusNode keep = FocusNode();

  /// Lets them go.
  void dispose() {
    line.dispose();
    name.dispose();
    delete.dispose();
    keep.dispose();
  }
}
