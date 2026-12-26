import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line at the end of the panel, which creates a category.
class NewCategoryRow extends StatefulWidget {
  /// Creates the line.
  const NewCategoryRow({
    required this.focusNode,
    required this.onCreate,
    super.key,
  });

  /// The focus of the field.
  final FocusNode focusNode;

  /// Creates the category with what is written; false when it was refused.
  final Future<bool> Function(String name) onCreate;

  @override
  State<NewCategoryRow> createState() => _NewCategoryRowState();
}

class _NewCategoryRowState extends State<NewCategoryRow> {
  // Between the line on top and the field.
  static const double _top = 14;

  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final isCreated = await widget.onCreate(_controller.text);
    if (isCreated && mounted) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Container(
      padding: EdgeInsets.only(top: metrics.snap(_top)),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LineFieldBox.panel(
              key: const ValueKey('field'),
              focusNode: widget.focusNode,
              child: TerminalTextField(
                controller: _controller,
                focusNode: widget.focusNode,
                semanticLabel: 'Nova categoria',
                style: typography.body.copyWith(color: colors.fg),
                hint: 'nova categoria',
                maxLength: maxCategoryNameLength,
                onSubmitted: (_) => _create(),
              ),
            ),
          ),
          SizedBox(width: metrics.snap(metrics.bodyCharacter)),
          TerminalButton(
            key: const ValueKey('create'),
            label: '+ criar',
            kind: TerminalButtonKind.primary,
            onPressed: _create,
          ),
        ],
      ),
    );
  }
}
