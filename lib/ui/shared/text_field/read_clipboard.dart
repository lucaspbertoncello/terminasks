import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The text of the clipboard, to be pasted into a field. Null when there is
/// none, or when it cannot be read now, which is reported.
Future<String?> readClipboard() async {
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
