import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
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

  // The names that are being created.
  final Set<String> _asked = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The focus stays in the field, for one more: Enter and the button had taken
  /// it away. A second click before the answer asks nothing more.
  Future<void> _create() async {
    widget.focusNode.requestFocus();
    final written = _controller.text;
    if (!_asked.add(written)) {
      return;
    }
    final isCreated = await widget.onCreate(written);
    _asked.remove(written);
    // Something else may have been written in the meantime.
    if (isCreated && mounted && _controller.text == written) {
      _controller.clear();
    }
  }

  /// Keeps the repeats of a held Enter from the field, which would ask again.
  KeyEventResult _stopRepeats(KeyEvent event) {
    return event is KeyRepeatEvent && isEnter(event)
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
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
              child: HearKeys(
                onKey: _stopRepeats,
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
