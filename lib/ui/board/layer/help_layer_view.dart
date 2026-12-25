import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/layer/layer_frame.dart';
import 'package:terminasks/ui/help/help_panel.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The help over the board. Besides Esc and the ground, `?` and `q` close it.
class HelpLayerView extends StatelessWidget {
  /// Creates the help.
  const HelpLayerView({required this.onClose, super.key});

  static const double _way = 8;

  // The letters and not the keys: `?` is not in the same place everywhere.
  static const Set<String> _closers = {'?', 'q'};

  /// Asks to close it.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return LayerFrame(
      arrival: TerminalTheme.of(context).motion.helpIn,
      way: _way,
      onClose: onClose,
      onKey: _hearKey,
      child: const HelpPanel(),
    );
  }

  KeyEventResult _hearKey(KeyEvent event) {
    if (event is! KeyDownEvent || !_closers.contains(event.character)) {
      return KeyEventResult.ignored;
    }
    onClose();
    return KeyEventResult.handled;
  }
}
