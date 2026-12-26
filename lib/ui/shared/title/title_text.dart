import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/render_title.dart';
import 'package:terminasks/ui/shared/title/title_wrap.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The title of a card or of a block of the agenda, or a text of a suggestion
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
    this.evensEnd = true,
    super.key,
  });

  /// What it says. Spaces in a row are shown as one, as in a browser.
  final String text;

  /// How its letters look.
  final TextStyle style;

  /// As [TitleWrap.maxLines].
  final int? maxLines;

  /// As [TitleWrap.splitsWords].
  final bool splitsWords;

  /// As [TitleWrap.fillsLine].
  final bool fillsLine;

  /// As [TitleWrap.evensEnd].
  final bool evensEnd;

  TitleWrap get _wrap {
    return TitleWrap(
      maxLines: maxLines,
      splitsWords: splitsWords,
      fillsLine: fillsLine,
      evensEnd: evensEnd,
    );
  }

  @override
  RenderTitle createRenderObject(BuildContext context) {
    return RenderTitle(
      text: text,
      style: style,
      wrap: _wrap,
      textScaler: MediaQuery.textScalerOf(context),
      metrics: TerminalTheme.of(context).metrics,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderTitle renderObject) {
    renderObject
      ..text = text
      ..style = style
      ..wrap = _wrap
      ..textScaler = MediaQuery.textScalerOf(context)
      ..metrics = TerminalTheme.of(context).metrics;
  }
}
