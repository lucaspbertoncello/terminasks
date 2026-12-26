import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A question and its two answers, the one that destroys and the one that
/// keeps.
///
/// In a room that is too narrow for one line, the question goes on in the next
/// ones, and the answers stay beside its first line.
class SmallQuestion extends StatelessWidget {
  /// Asks [text].
  const SmallQuestion({
    required this.text,
    required this.confirmLabel,
    required this.keepLabel,
    required this.onConfirm,
    required this.onKeep,
    this.confirmFocus,
    this.keepFocus,
    this.startRoom = defaultStartRoom,
    this.endRoom = defaultEndRoom,
    super.key,
  });

  /// The room before the question when nothing is said.
  static const double defaultStartRoom = 10;

  /// The room after the answers when nothing is said.
  static const double defaultEndRoom = 6;

  static const double _gap = 6;

  /// What is asked.
  final String text;

  /// What the answer that destroys says.
  final String confirmLabel;

  /// What the answer that keeps says.
  final String keepLabel;

  /// What the answer that destroys does.
  final VoidCallback onConfirm;

  /// What the answer that keeps does.
  final VoidCallback onKeep;

  /// The focus of the answer that destroys, when who uses it needs to give it.
  final FocusNode? confirmFocus;

  /// The focus of the answer that keeps, when who uses it needs to give it.
  final FocusNode? keepFocus;

  /// The room before the question.
  final double startRoom;

  /// The room after the answers.
  final double endRoom;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    return Padding(
      padding: EdgeInsets.only(
        left: metrics.snap(startRoom),
        right: metrics.snap(endRoom),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Centered, a button could start in the middle of a pixel.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: TallSmallText(
              child: WholeWidth(
                child: Text(
                  text,
                  style: theme.typography.small.copyWith(
                    color: theme.colors.fg2,
                  ),
                ),
              ),
            ),
          ),
          gap,
          SmallButton(
            key: const ValueKey('confirm'),
            label: confirmLabel,
            kind: SmallButtonKind.confirm,
            focusNode: confirmFocus,
            onPressed: onConfirm,
          ),
          gap,
          SmallButton(
            key: const ValueKey('keep'),
            label: keepLabel,
            focusNode: keepFocus,
            onPressed: onKeep,
          ),
        ],
      ),
    );
  }
}
