import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The name of a category, written over. Enter saves it, and so does whatever
/// takes the focus away, but for another window.
class CategoryNameField extends StatefulWidget {
  /// Creates the field over [name].
  const CategoryNameField({
    required this.name,
    required this.focusNode,
    required this.onRename,
    super.key,
  });

  /// The saved name.
  final String name;

  /// The focus of the field, the same one while it is on the screen.
  final FocusNode focusNode;

  /// Saves what is written; false when it was refused, and [name] is back.
  final Future<bool> Function(String name) onRename;

  @override
  State<CategoryNameField> createState() => _CategoryNameFieldState();
}

class _CategoryNameFieldState extends State<CategoryNameField> {
  // The cursor starts before the name, as in a browser.
  late final TextEditingController _controller =
      TextEditingController.fromValue(
        TextEditingValue(
          text: widget.name,
          selection: const TextSelection.collapsed(offset: 0),
        ),
      );

  // The name as it is known to be saved. The list tells it a little later.
  late String _saved;

  // What was asked for and has no answer yet.
  String? _asked;

  @override
  void initState() {
    super.initState();
    _saved = widget.name;
    widget.focusNode.addListener(_saveWhenLeft);
  }

  @override
  void didUpdateWidget(CategoryNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name == oldWidget.name) {
      return;
    }
    // What the person is writing stays.
    final isUntouched = _controller.text == _saved && _asked == null;
    _saved = widget.name;
    if (isUntouched) {
      _controller.show(_saved);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_saveWhenLeft);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return LineFieldBox.panel(
      key: const ValueKey('name'),
      focusNode: widget.focusNode,
      child: TerminalTextField(
        controller: _controller,
        focusNode: widget.focusNode,
        semanticLabel: 'Nome da categoria',
        style: typography.body.copyWith(color: colors.fg),
        maxLength: maxCategoryNameLength,
        onSubmitted: (_) => _saveAndStay(),
      ),
    );
  }

  /// Enter has just let the focus go.
  void _saveAndStay() {
    widget.focusNode.requestFocus();
    unawaited(_save());
  }

  /// While another window has the keyboard, the root holds the focus.
  void _saveWhenLeft() {
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (!widget.focusNode.hasFocus && primaryFocus != rootScope) {
      unawaited(_save());
    }
  }

  /// Asks for what is written, unless it is the saved name or was asked
  /// already.
  Future<void> _save() async {
    final written = _controller.text;
    if (written == _asked) {
      return;
    }
    if (_asked == null && written.trim() == _saved) {
      _controller.show(_saved);
      return;
    }
    _asked = written;
    final isAccepted = await widget.onRename(written);
    if (!mounted) {
      return;
    }
    if (isAccepted) {
      _saved = written.trim();
    }
    // Something else may have been asked or written in the meantime.
    if (_asked == written) {
      _asked = null;
    }
    if (_controller.text == written) {
      _controller.show(_saved);
    }
  }
}
