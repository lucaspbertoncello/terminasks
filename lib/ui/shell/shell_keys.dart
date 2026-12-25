import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

/// Answers the keys that work anywhere in the app: `c` changes the tone. With
/// something open over the board, the keys are of what is open.
///
/// It takes the focus when it appears, so the keys work with no click before,
/// and gets it back when what is inside lets it go.
class ShellKeys extends ConsumerStatefulWidget {
  /// Creates the keys around [child].
  const ShellKeys({required this.child, super.key});

  /// The whole app.
  final Widget child;

  @override
  ConsumerState<ShellKeys> createState() => _ShellKeysState();
}

class _ShellKeysState extends ConsumerState<ShellKeys> {
  // The letter and not the key: a capital C is another one.
  static const String _toneLetter = 'c';

  // The keys that were down when something opened or closed over the board, and
  // still are. Their repeats are for nobody: Space held on the button of a new
  // task would write in the title.
  Set<LogicalKeyboardKey> _spent = {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      openLayerProvider,
      (_, _) => _spent = {...HardwareKeyboard.instance.logicalKeysPressed},
    );
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      autofocus: true,
      onKeyEvent: (_, event) => _answer(event),
      child: widget.child,
    );
  }

  KeyEventResult _answer(KeyEvent event) {
    if (event is KeyRepeatEvent && _spent.contains(event.logicalKey)) {
      return KeyEventResult.handled;
    }
    _spent.remove(event.logicalKey);
    // Holding a key sends events of another type.
    final isPress = event is KeyDownEvent;
    final hasLayer = ref.read(openLayerProvider) != null;
    if (!isPress || hasLayer || _hasModifier() || _isWriting()) {
      return KeyEventResult.ignored;
    }
    if (event.character != _toneLetter) {
      return KeyEventResult.ignored;
    }
    ref.read(toneProvider.notifier).toggle();
    return KeyEventResult.handled;
  }

  bool _hasModifier() {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed;
  }

  /// Whether the focus is in a text field, where every key is text.
  bool _isWriting() {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused?.findAncestorWidgetOfExactType<EditableText>() != null;
  }
}
