import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Pastes into a field what a browser would let into it: in a field of one
/// line, each break of a line is a space, and the last ones are left out.
///
/// It takes the place of the action of the [EditableText], which only joins the
/// lines.
class PasteAsBrowser extends Action<PasteTextIntent> {
  /// Creates the action of the field that has this key.
  PasteAsBrowser(this._field);

  static final RegExp _lineBreak = RegExp(r'\r\n?|\n');
  static final RegExp _lastLineBreaks = RegExp(r'[\r\n]+$');

  final GlobalKey<EditableTextState> _field;

  @override
  void invoke(PasteTextIntent intent) => unawaited(_paste(intent.cause));

  Future<void> _paste(SelectionChangedCause cause) async {
    final pasted = await _readClipboard();
    // The field may have left the screen in the meantime.
    final field = _field.currentState;
    if (pasted == null || field == null) {
      return;
    }
    final TextEditingValue(:text, :selection) = field.textEditingValue;
    if (!selection.isValid) {
      return;
    }
    final written = field.widget.maxLines == 1
        ? pasted.replaceFirst(_lastLineBreaks, '').replaceAll(_lineBreak, ' ')
        : pasted.replaceAll(_lineBreak, '\n');
    field.userUpdateTextEditingValue(
      TextEditingValue(
        text: text.replaceRange(selection.start, selection.end, written),
        selection: TextSelection.collapsed(
          offset: selection.start + written.length,
        ),
      ),
      cause,
    );
  }

  Future<String?> _readClipboard() async {
    try {
      return (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    } on PlatformException catch (error, stack) {
      // Another program may be holding the clipboard.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'terminasks',
          context: ErrorDescription('while pasting into a field'),
        ),
      );
      return null;
    }
  }
}
