import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/command/command_text_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/keys/answer_enter_and_escape.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The line where a command is written, with the focus from the start.
///
/// Enter, Esc and whatever takes the focus elsewhere in the app close it, all
/// in silence. Another window does not: the line is there on the way back.
class CommandLine extends ConsumerStatefulWidget {
  /// Creates the line, empty, as wide as its room.
  const CommandLine({required this.onRun, super.key});

  /// Hears what is written when Enter is pressed, once the line closed and the
  /// focus is back where it was.
  final void Function(String text) onRun;

  @override
  ConsumerState<CommandLine> createState() => _CommandLineState();
}

class _CommandLineState extends ConsumerState<CommandLine> {
  final TextEditingController _text = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late final FocusNode _focus = FocusNode()..addListener(_closeWhenLeft);

  @override
  void initState() {
    super.initState();
    // The text lives for as long as the line is on the screen.
    ref.listenManual(commandTextProvider, (_, _) {});
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FieldTapArea(
      key: const ValueKey('command'),
      focusNode: _focus,
      child: HearKeys(
        onKey: _hearKey,
        child: _Line(
          text: _text,
          scroll: _scroll,
          focusNode: _focus,
          onChanged: (text) =>
              ref.read(commandTextProvider.notifier).write(text),
        ),
      ),
    );
  }

  KeyEventResult _hearKey(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      return _hearTab(event);
    }
    return answerEnterAndEscape(event, onEnter: _run, onEscape: _close);
  }

  /// Tab never leaves the line, with Shift or without it. With Ctrl or Alt it
  /// is a shortcut of the system.
  KeyEventResult _hearTab(KeyEvent event) {
    if (event is KeyUpEvent ||
        hasCommandKey(HardwareKeyboard.instance.logicalKeysPressed)) {
      return KeyEventResult.ignored;
    }
    ref.read(commandTextProvider.notifier).complete();
    final completed = ref.read(commandTextProvider);
    _text.value = TextEditingValue(
      text: completed,
      selection: TextSelection.collapsed(offset: completed.length),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _showEnd());
    return KeyEventResult.handled;
  }

  /// Flutter only follows the cursor when it is the person who moves it.
  void _showEnd() {
    if (_scroll.hasClients) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  }

  void _run() {
    final onRun = widget.onRun;
    final written = _text.text;
    _close();
    // The focus moves in a microtask: after it, a command may take it on.
    scheduleMicrotask(() => onRun(written));
  }

  /// Closes the line, unless something else is open by now.
  void _close() {
    if (ref.read(openLayerProvider) is CommandLineLayer) {
      ref.read(openLayerProvider.notifier).finish();
    }
  }

  /// While another window has the keyboard, the root holds the focus.
  void _closeWhenLeft() {
    final FocusManager(:primaryFocus, :rootScope) = FocusManager.instance;
    if (!_focus.hasFocus && primaryFocus != rootScope) {
      _close();
    }
  }
}

/// The prompt and the field after it.
class _Line extends StatelessWidget {
  const _Line({
    required this.text,
    required this.scroll,
    required this.focusNode,
    required this.onChanged,
  });

  static const double _height = 26;

  // Between the edges of the field and what is written, in characters.
  static const double _fieldSide = 0.4;

  final TextEditingController text;
  final ScrollController scroll;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final character = metrics.smallCharacter;
    final promptWidth = metrics.snap(character);
    return SizedBox(
      height: metrics.snap(_height),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: promptWidth,
            child: WholeMiddle(
              // The field already has its name.
              child: ExcludeSemantics(
                child: Text(
                  ':',
                  key: const ValueKey('prompt'),
                  softWrap: false,
                  style: typography.small.copyWith(
                    color: colors.violet,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              key: const ValueKey('field'),
              padding: EdgeInsets.only(
                left: metrics.snap((1 + _fieldSide) * character) - promptWidth,
                right: metrics.snap(_fieldSide * character),
              ),
              child: WholeMiddle(
                child: TerminalTextField(
                  controller: text,
                  scrollController: scroll,
                  focusNode: focusNode,
                  semanticLabel: 'Comando',
                  style: typography.smallField.copyWith(color: colors.fg),
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
