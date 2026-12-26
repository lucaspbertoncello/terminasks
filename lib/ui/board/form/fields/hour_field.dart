import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/time_options.dart';
import 'package:terminasks/domain/tasks/form/typed_time.dart';
import 'package:terminasks/ui/board/form/pickers/hour_picker.dart';
import 'package:terminasks/ui/shared/field_box/line_field_box.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_command_pressed.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// An hour that is written, or chosen in the list that opens with the focus.
/// What was typed stays until the field is left, or Enter is pressed: then it
/// becomes an hour, or goes back to the last one.
class HourField extends StatefulWidget {
  /// Creates the field over [time].
  const HourField({
    required this.time,
    required this.semanticLabel,
    required this.options,
    required this.isOpen,
    required this.onShow,
    required this.onTime,
    required this.onSound,
    this.blockStart,
    this.onFocus,
    super.key,
  });

  /// The hour of the form; null when it was never set.
  final ClockTime? time;

  /// The name the screen reader says, of the field and of its list.
  final String semanticLabel;

  /// Gives the hours of the list.
  final List<ClockTime> Function() options;

  /// The start of the block, when the list says how long each hour makes it.
  final ClockTime? blockStart;

  /// Whether the list is open.
  final bool isOpen;

  /// Asks for the list to be open, or to close.
  final void Function({required bool isOpen}) onShow;

  /// Hears the hour that was written or chosen, when it is another one.
  final ValueChanged<ClockTime> onTime;

  /// Plays the hour that is chosen, and the one that is not an hour.
  final SoundPlayer onSound;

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
      // The end goes along with the start after Tab selected it.
      _controller.showInPlace(widget.time?.code ?? '');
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
    widget.onShow(isOpen: hasFocus);
  }

  ClockTime? get _written => parseTypedTime(_controller.text) ?? widget.time;

  /// Takes what is written. What is not an hour is heard, unless nobody touched
  /// the field: one that was always empty is left as it is.
  void _accept() {
    final isTouched = _controller.text != (widget.time?.code ?? '');
    if (isTouched && parseTypedTime(_controller.text) == null) {
      widget.onSound(AppSound.error);
    }
    _take(_written);
  }

  /// Writes [time] and, when it is another one, tells it.
  void _take(ClockTime? time) {
    _controller.show(time?.code ?? '');
    if (time != null && time != widget.time) {
      widget.onTime(time);
    }
  }

  void _choose(ClockTime time) {
    _take(time);
    widget.onSound(AppSound.tick);
    widget.onShow(isOpen: false);
  }

  /// A click opens the list again when the focus was here already; if not, the
  /// focus brings it.
  void _hearPress(PointerDownEvent press) {
    if (_hadFocus && press.buttons == kPrimaryButton) {
      widget.onShow(isOpen: true);
    }
  }

  KeyEventResult _hearKey(KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    if (isEnter(event)) {
      return event is KeyDownEvent ? _hearEnter() : KeyEventResult.ignored;
    }
    final isLater = event.logicalKey == LogicalKeyboardKey.arrowDown;
    if (!isLater && event.logicalKey != LogicalKeyboardKey.arrowUp) {
      return KeyEventResult.ignored;
    }
    _take(steppedTime(_written, isLater: isLater));
    widget.onSound(AppSound.tick);
    return KeyEventResult.handled;
  }

  /// Takes the hour and closes the list. Only with the list closed, or with
  /// Ctrl or the command key, Enter goes on to who saves.
  KeyEventResult _hearEnter() {
    _accept();
    if (!widget.isOpen || isCommandPressed()) {
      return KeyEventResult.ignored;
    }
    widget.onShow(isOpen: false);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return HourPicker(
      semanticLabel: widget.semanticLabel,
      options: widget.options,
      chosen: widget.time,
      blockStart: widget.blockStart,
      isOpen: widget.isOpen,
      onClose: () => widget.onShow(isOpen: false),
      onChoose: _choose,
      field: Listener(
        onPointerDown: _hearPress,
        child: LineFieldBox(
          focusNode: _focus,
          child: HearKeys(
            onKey: _hearKey,
            child: TerminalTextField(
              controller: _controller,
              focusNode: _focus,
              semanticLabel: widget.semanticLabel,
              style: typography.field.copyWith(color: colors.fg),
              hint: 'hh:mm',
              maxLength: _letters,
            ),
          ),
        ),
      ),
    );
  }
}
