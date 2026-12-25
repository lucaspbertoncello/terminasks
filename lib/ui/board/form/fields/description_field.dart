import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/scroll/scroll_area_layout.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scrollbar.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The description of the task, of many lines, which scrolls inside its box.
class DescriptionField extends StatefulWidget {
  /// Creates the field over [description].
  const DescriptionField({
    required this.description,
    required this.onChanged,
    super.key,
  });

  /// What the form has.
  final String description;

  /// Hears each change that the person makes.
  final ValueChanged<String> onChanged;

  @override
  State<DescriptionField> createState() => _DescriptionFieldState();
}

class _DescriptionFieldState extends State<DescriptionField> {
  static const double _height = 88;

  // Above and below the text, inside the border.
  static const double _inset = 7;

  late final TextEditingController _controller = TextEditingController(
    text: widget.description,
  );
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(DescriptionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.description != oldWidget.description) {
      _controller.show(widget.description);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final text = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(metrics.bodyCharacter),
        vertical: metrics.snap(_inset),
      ),
      child: TerminalTextField(
        controller: _controller,
        focusNode: _focus,
        scrollController: _scroll,
        semanticLabel: 'Descrição',
        style: typography.body.copyWith(color: colors.fg),
        hint: 'detalhes e o próximo passo',
        maxLength: maxTaskDescriptionLength,
        isMultiline: true,
        onChanged: widget.onChanged,
      ),
    );
    return FieldTapArea(
      focusNode: _focus,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (_, _) => FieldBox(
          isFocused: _focus.hasFocus,
          height: _height,
          radius: TerminalCorners.control,
          borderColor: colors.line2,
          padding: EdgeInsets.zero,
          child: ScrollAreaLayout(
            axis: Axis.vertical,
            content: text,
            bar: TerminalScrollbar(controller: _scroll, axis: Axis.vertical),
          ),
        ),
      ),
    );
  }
}
