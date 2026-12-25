import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Why the form could not be saved. When it shows, or says something else, what
/// scrolls around it goes to it.
///
/// Who changes the form tells the screen reader.
class FailureLine extends StatefulWidget {
  /// Creates the line that says [text].
  const FailureLine(this.text, {super.key});

  /// Why.
  final String text;

  @override
  State<FailureLine> createState() => _FailureLineState();
}

class _FailureLineState extends State<FailureLine> {
  @override
  void initState() {
    super.initState();
    _bringIntoView();
  }

  @override
  void didUpdateWidget(FailureLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      _bringIntoView();
    }
  }

  /// Scrolls to the line once it has its place. The focus stays where it is.
  void _bringIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return Text(
      widget.text,
      style: typography.small.copyWith(color: colors.red),
    );
  }
}
