import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/render_title.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The title of a card or of a block of the agenda, or the name of a suggestion
/// of the command line, broken as in today's app.
///
/// It takes all the width it is given, which has to have an end, and as many
/// lines as it needs. The screen reader does not hear it: who uses it says the
/// label.
class TitleText extends LeafRenderObjectWidget {
  /// Writes [text] in [style], which is used as it is, without inheriting
  /// anything: it has to bring the color.
  const TitleText(
    this.text, {
    required this.style,
    this.maxLines,
    this.splitsWords = true,
    this.fillsLine = false,
    super.key,
  }) : assert(maxLines == null || maxLines > 0, 'A title has a line');

  /// What it says. Spaces in a row are shown as one, as in a browser.
  final String text;

  /// How its letters look.
  final TextStyle style;

  /// How many lines it may have. A title that goes on ends in `…`.
  final int? maxLines;

  /// Whether a word that is wider than the line goes on in the next one, as in
  /// a card. Otherwise it is cut at the edge, as in the agenda.
  final bool splitsWords;

  /// Whether it is one line only, which takes as many letters as fit before
  /// `…`, as a browser cuts a line that does not wrap.
  final bool fillsLine;

  @override
  RenderTitle createRenderObject(BuildContext context) {
    return RenderTitle(
      text: text,
      style: style,
      maxLines: maxLines,
      splitsWords: splitsWords,
      fillsLine: fillsLine,
      textScaler: MediaQuery.textScalerOf(context),
      metrics: TerminalTheme.of(context).metrics,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderTitle renderObject) {
    renderObject
      ..text = text
      ..style = style
      ..maxLines = maxLines
      ..splitsWords = splitsWords
      ..fillsLine = fillsLine
      ..textScaler = MediaQuery.textScalerOf(context)
      ..metrics = TerminalTheme.of(context).metrics;
  }
}
