import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/line_focus.dart';

/// The focus of each thing of one line of the categories that the panel may
/// send it to, and of the line. The colors keep their own, as radio buttons.
final class CategoryRowFocus extends LineFocus {
  /// The focus of the field with the name.
  final FocusNode name = FocusNode();

  /// The focus of `excluir`, before the question.
  final FocusNode delete = FocusNode();

  /// The focus of `manter`, in the question.
  final FocusNode keep = FocusNode();

  @override
  void dispose() {
    name.dispose();
    delete.dispose();
    keep.dispose();
    super.dispose();
  }
}
