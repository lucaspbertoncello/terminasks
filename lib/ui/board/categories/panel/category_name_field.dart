import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The name of a category, written over.
class CategoryNameField extends StatefulWidget {
  /// Creates the field over [name].
  const CategoryNameField({
    required this.name,
    required this.focusNode,
    required this.onSubmitted,
    super.key,
  });

  /// The saved name.
  final String name;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Hears Enter, with what is written.
  final ValueChanged<String> onSubmitted;

  @override
  State<CategoryNameField> createState() => _CategoryNameFieldState();
}

class _CategoryNameFieldState extends State<CategoryNameField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name,
  );

  @override
  void didUpdateWidget(CategoryNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != oldWidget.name) {
      _controller.show(widget.name);
    }
  }

  @override
  void dispose() {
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
        onSubmitted: widget.onSubmitted,
      ),
    );
  }
}
