import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/fields/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The title of the task, and what is missing when it is saved without one.
class TitleField extends StatefulWidget {
  /// Creates the field over [title].
  const TitleField({
    required this.title,
    required this.focusNode,
    required this.isMissing,
    required this.onChanged,
    super.key,
  });

  /// What the form has.
  final String title;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Whether the form asked to be saved without a title.
  final bool isMissing;

  /// Hears each change that the person makes.
  final ValueChanged<String> onChanged;

  @override
  State<TitleField> createState() => _TitleFieldState();
}

class _TitleFieldState extends State<TitleField> {
  static const String _error = 'Dê um título à tarefa.';
  static const double _gap = 7;
  static const double _errorHeight = 24;
  static const double _errorTop = 2;

  late final TextEditingController _controller = TextEditingController(
    text: widget.title,
  );

  @override
  void didUpdateWidget(TitleField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.title != oldWidget.title) {
      _controller.show(widget.title);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final isMissing = widget.isMissing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LineFieldBox(
          key: const ValueKey('titleField'),
          focusNode: widget.focusNode,
          // The error belongs to the field, for the screen reader. Windows
          // hands it the tooltip, and not the hint.
          child: MergeSemantics(
            child: Semantics(
              hint: isMissing ? _error : null,
              tooltip: isMissing ? _error : null,
              validationResult: isMissing
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: TerminalTextField(
                controller: _controller,
                focusNode: widget.focusNode,
                semanticLabel: 'Título',
                style: typography.body.copyWith(color: colors.fg),
                hint: 'o que precisa ser feito',
                maxLength: maxTaskTitleLength,
                onChanged: widget.onChanged,
              ),
            ),
          ),
        ),
        if (isMissing) ...[
          SizedBox(height: metrics.snap(_gap)),
          ExcludeSemantics(
            child: SizedBox(
              key: const ValueKey('titleError'),
              height: metrics.snap(_errorHeight),
              child: Padding(
                padding: EdgeInsets.only(top: metrics.snap(_errorTop)),
                child: Text(
                  _error,
                  style: typography.small.copyWith(color: colors.red),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
