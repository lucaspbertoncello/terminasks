import 'package:flutter/widgets.dart';

/// The focus of each thing of one line of the categories that the panel may
/// send it to. The colors keep their own, as radio buttons.
final class CategoryRowFocus {
  /// The focus of the field with the name.
  final FocusNode name = FocusNode();

  /// The focus of `excluir`, before the question.
  final FocusNode delete = FocusNode();

  /// The focus of `manter`, in the question.
  final FocusNode keep = FocusNode();

  /// Lets the three go.
  void dispose() {
    name.dispose();
    delete.dispose();
    keep.dispose();
  }
}
