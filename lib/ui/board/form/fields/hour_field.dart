import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/typed_time.dart';
import 'package:terminasks/ui/board/form/fields/line_field_box.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// An hour that is written. What was typed stays until the field is left, or
/// Enter is pressed: then it becomes an hour, or goes back to the last one.
class HourField extends StatefulWidget {
  /// Creates the field over [time].
  const HourField({
    required this.time,
    required this.semanticLabel,
    required this.onTime,
    this.onFocus,
    super.key,
  });

  /// The hour of the form; null when it was never set.
  final ClockTime? time;

  /// The name the screen reader says.
  final String semanticLabel;

  /// Hears the hour that was written, when it is another one.
  final ValueChanged<ClockTime> onTime;

  /// Hears that the field took the focus.
  final VoidCallback? onFocus;

  @override
  State<HourField> createState() => _HourFieldState();
}

class _HourFieldState extends State<HourField> {
  // As `09:30`.
  static const int _letters = 5;

  late final TextEditingController _controller = TextEditingController(
    text: widget.time?.code ?? '',
  );
  late final FocusNode _focus = FocusNode()..addListener(_hearFocus);
  bool _hadFocus = false;

  @override
  void didUpdateWidget(HourField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.time != oldWidget.time) {
      _showFromForm(widget.time?.code ?? '');
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _hearFocus() {
    final hasFocus = _focus.hasFocus;
    if (hasFocus == _hadFocus) {
      return;
    }
    _hadFocus = hasFocus;
    if (hasFocus) {
      widget.onFocus?.call();
    } else {
      _accept();
    }
  }

  /// Shows the hour of the form. When all of the old one was selected, all of
  /// the new one is: the end goes along with the start after Tab selected it.
  void _showFromForm(String shown) {
    final selection = _controller.selection;
    final isAllSelected =
        !selection.isCollapsed &&
        selection.start == 0 &&
        selection.end == _controller.text.length;
    _controller.show(shown);
    if (isAllSelected) {
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: shown.length,
      );
    }
  }

  void _accept() {
    final typed = parseTypedTime(_controller.text);
    _controller.show((typed ?? widget.time)?.code ?? '');
    if (typed != null && typed != widget.time) {
      widget.onTime(typed);
    }
  }

  /// Takes the hour before Enter goes on to who saves.
  KeyEventResult _hearEnter(FocusNode node, KeyEvent event) {
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (isEnter && event is KeyDownEvent) {
      _accept();
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return LineFieldBox(
      focusNode: _focus,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _hearEnter,
        child: TerminalTextField(
          controller: _controller,
          focusNode: _focus,
          semanticLabel: widget.semanticLabel,
          style: typography.body.copyWith(color: colors.fg),
          hint: 'hh:mm',
          maxLength: _letters,
        ),
      ),
    );
  }
}
