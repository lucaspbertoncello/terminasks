import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/shared/text_field/paste_as_browser.dart';
import 'package:terminasks/ui/shared/text_field/select_on_tab.dart';
import 'package:terminasks/ui/shared/text_field/text_cursor.dart';
import 'package:terminasks/ui/shared/text_field/text_field_hint.dart';
import 'package:terminasks/ui/shared/text_field/text_length_limit.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Text that is written: only the text, since the box around it belongs to who
/// uses it. Tab that reaches one of a single line selects all of it.
class TerminalTextField extends StatefulWidget {
  /// Creates a field over the text of [controller].
  const TerminalTextField({
    required this.controller,
    required this.focusNode,
    required this.semanticLabel,
    required this.style,
    this.hint,
    this.hintWeight,
    this.maxLength,
    this.isMultiline = false,
    this.isObscured = false,
    this.onChanged,
    this.onSubmitted,
    this.scrollController,
    super.key,
  });

  /// The text and what is selected in it.
  final TextEditingController controller;

  /// The focus of the field.
  final FocusNode focusNode;

  /// The name the screen reader says.
  final String semanticLabel;

  /// The style of the text and of the [hint].
  final TextStyle style;

  /// What shows while there is no text; the screen reader does not hear it.
  final String? hint;

  /// The weight of the [hint], when it is not the one of the [style].
  final FontWeight? hintWeight;

  /// The most letters that can be written; null has no limit.
  final int? maxLength;

  /// Whether the text goes on in other lines.
  final bool isMultiline;

  /// Whether a dot takes the place of each letter, also for the screen reader,
  /// and nothing of the text can be copied or cut. Of a single line only.
  final bool isObscured;

  /// Hears each change that the person makes.
  final ValueChanged<String>? onChanged;

  /// Hears Enter, which also lets the focus go. With [isMultiline], Enter only
  /// opens a line.
  final ValueChanged<String>? onSubmitted;

  /// How far the text is scrolled, for who draws a bar for it or scrolls it.
  final ScrollController? scrollController;

  @override
  State<TerminalTextField> createState() => _TerminalTextFieldState();
}

class _TerminalTextFieldState extends State<TerminalTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  late final Map<Type, Action<Intent>> _actions = {
    PasteTextIntent: PasteAsBrowser(editableTextKey),
  };

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    // One thing for the screen reader: the name and what is written.
    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel,
        child: Shortcuts(
          shortcuts: _shortcuts,
          child: Actions(
            actions: _actions,
            child: _gestures.buildGestureDetector(
              behavior: HitTestBehavior.translucent,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  if (widget.hint case final hint?)
                    TextFieldHint(
                      hint,
                      style: style.copyWith(fontWeight: widget.hintWeight),
                      controller: widget.controller,
                      isMultiline: widget.isMultiline,
                    ),
                  // The selection shows only with the focus, as in a browser.
                  SelectOnTab(
                    focusNode: widget.focusNode,
                    child: ListenableBuilder(
                      listenable: widget.focusNode,
                      builder: (_, _) => _Editable(
                        widget,
                        editableKey: editableTextKey,
                        style: style,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Ctrl+Y does again, as in the browser. Flutter only has Ctrl+Shift+Z.
  Map<ShortcutActivator, Intent> get _shortcuts {
    return switch (defaultTargetPlatform) {
      TargetPlatform.windows || TargetPlatform.linux => const {
        SingleActivator(LogicalKeyboardKey.keyY, control: true): RedoTextIntent(
          SelectionChangedCause.keyboard,
        ),
      },
      _ => const {},
    };
  }
}

/// The text of a field and its cursor.
class _Editable extends StatelessWidget {
  const _Editable(this.field, {required this.editableKey, required this.style});

  final TerminalTextField field;
  final GlobalKey<EditableTextState> editableKey;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics, :tints) = theme;
    final cursor = textCursor(style, theme);
    return EditableText(
      key: editableKey,
      controller: field.controller,
      focusNode: field.focusNode,
      scrollController: field.scrollController,
      // Flutter follows the middle of the cursor, which may be on half a pixel.
      scrollPhysics: field.isMultiline ? WholePixelPhysics(metrics) : null,
      style: style,
      cursorColor: colors.accent,
      cursorWidth: metrics.hairline,
      cursorHeight: cursor.height,
      cursorOffset: cursor.offset,
      // Only the phones of Apple use it.
      backgroundCursorColor: colors.fg3,
      selectionColor: field.focusNode.hasFocus ? tints.selection : null,
      selectAllOnFocus: false,
      maxLines: field.isMultiline ? null : 1,
      obscureText: field.isObscured,
      obscuringCharacter: '•',
      inputFormatters: [
        if (field.maxLength case final maxLength?) TextLengthLimit(maxLength),
      ],
      // Flutter would add a bar of its own, with another look.
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false, overscroll: false),
      // The mouse is heard by the gestures around it.
      rendererIgnoresPointer: true,
      onChanged: field.onChanged,
      onSubmitted: field.onSubmitted,
    );
  }
}
