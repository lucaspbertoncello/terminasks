import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/text_field/field_editable.dart';
import 'package:terminasks/ui/shared/text_field/paste_as_browser.dart';
import 'package:terminasks/ui/shared/text_field/select_on_tab.dart';
import 'package:terminasks/ui/shared/text_field/text_field_hint.dart';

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
    this.editableKey,
    this.inputFormatters = const [],
    this.mouseCursor,
    this.strut,
    this.padding = EdgeInsets.zero,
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

  /// Reaches the text on the screen, for who asks where its letters are or
  /// changes them as the person does.
  final GlobalKey<EditableTextState>? editableKey;

  /// What each change goes through, before [maxLength].
  final List<TextInputFormatter> inputFormatters;

  /// The cursor of the mouse over the text; without it, the one of writing.
  final MouseCursor? mouseCursor;

  /// The height of each line, when it is not left to the letters in it.
  final StrutStyle? strut;

  /// The room around the text that is part of the field: a press there is on the
  /// nearest letter.
  final EdgeInsets padding;

  @override
  State<TerminalTextField> createState() => _TerminalTextFieldState();
}

class _TerminalTextFieldState extends State<TerminalTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  late final GlobalKey<EditableTextState> editableTextKey =
      widget.editableKey ?? GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  late final Map<Type, Action<Intent>> _actions = {
    // Who uses the field may have another above it.
    PasteTextIntent: Action<PasteTextIntent>.overridable(
      defaultAction: PasteAsBrowser(editableTextKey),
      context: context,
    ),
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
              child: Padding(
                padding: widget.padding,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    if (widget.hint case final hint?)
                      TextFieldHint(
                        hint,
                        style: style.copyWith(fontWeight: widget.hintWeight),
                        controller: widget.controller,
                        isMultiline: widget.isMultiline,
                        strut: widget.strut,
                      ),
                    // The selection shows only with the focus, as in a browser.
                    SelectOnTab(
                      focusNode: widget.focusNode,
                      child: ListenableBuilder(
                        listenable: widget.focusNode,
                        builder: (_, _) => FieldEditable(
                          editableKey: editableTextKey,
                          controller: widget.controller,
                          focusNode: widget.focusNode,
                          style: style,
                          isMultiline: widget.isMultiline,
                          isObscured: widget.isObscured,
                          inputFormatters: widget.inputFormatters,
                          scrollController: widget.scrollController,
                          strut: widget.strut,
                          mouseCursor: widget.mouseCursor,
                          maxLength: widget.maxLength,
                          onChanged: widget.onChanged,
                          onSubmitted: widget.onSubmitted,
                        ),
                      ),
                    ),
                  ],
                ),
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
