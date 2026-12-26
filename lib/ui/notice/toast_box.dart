import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/floating/floating_box.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/shared/whole_width/whole_height.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A notice that floats over the app. It comes up as it appears and goes down
/// as it leaves.
class ToastBox extends StatelessWidget {
  /// Creates the notice that says [text].
  const ToastBox(
    this.text, {
    required this.isLeaving,
    required this.onGone,
    super.key,
  });

  // From how far below it comes, and how small; how far down it leaves.
  static const double _wayIn = 10;
  static const double _firstScale = 0.98;
  static const double _wayOut = 6;

  /// What it says.
  final String text;

  /// Whether it is on its way out.
  final bool isLeaving;

  /// Tells that it is not seen anymore.
  final VoidCallback onGone;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    return TweenAnimationBuilder(
      // From 0 to 1 it arrives, and from 1 to 2 it leaves.
      tween: Tween<double>(begin: 0, end: isLeaving ? 2 : 1),
      duration: isLeaving ? motion.toastOut : motion.toastIn,
      curve: isLeaving ? motion.soft : motion.glide,
      onEnd: isLeaving ? onGone : null,
      builder: (_, at, box) => Opacity(
        opacity: at <= 1 ? at : 2 - at,
        child: Transform.translate(
          offset: Offset(0, at <= 1 ? (1 - at) * _wayIn : (at - 1) * _wayOut),
          child: Transform.scale(
            scale: at < 1 ? _firstScale + (1 - _firstScale) * at : 1,
            child: box,
          ),
        ),
      ),
      child: _Notice(text),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text) : super(key: const ValueKey('toast'));

  static const double _radius = 5;
  static const double _padding = 7;

  // At each side, in characters.
  static const double _sidePadding = 1.6;

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final (colors, metrics) = (theme.colors, theme.metrics);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_sidePadding * metrics.smallCharacter),
        vertical: metrics.snap(_padding),
      ),
      decoration: floatingBox(
        theme,
        radius: _radius,
        shadow: browserShadow(
          color: colors.shadow,
          down: 14,
          blur: 30,
          spread: -12,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.snap(metrics.smallCharacter),
        children: [
          TerminalGlyph(TerminalGlyphShape.check, color: colors.green),
          Flexible(
            child: WholeHeight(
              child: WholeWidth(
                child: Text(
                  text,
                  style: theme.typography.notice.copyWith(color: colors.fg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
