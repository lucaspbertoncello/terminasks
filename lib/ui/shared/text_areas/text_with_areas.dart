import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';
import 'package:terminasks/ui/shared/text_areas/text_area_parent_data.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A paragraph with [areas] that react by themselves, under its letters.
///
/// It has the size of the paragraph, and the mouse only finds an area on its
/// pieces. All those under it light up; the click and the cursor belong to the
/// last one. The areas are told apart by their order: the state of each one is
/// kept while it has the same place among them.
///
/// A stretch whose style asks for a line across it gets the one of the titles.
class TextWithAreas extends StatelessWidget {
  /// Creates the paragraph [text].
  const TextWithAreas(
    this.text, {
    required this.areas,
    required this.strut,
    this.sides = 0,
    super.key,
  });

  /// What is written, whose own style is the one of the common letters.
  final TextSpan text;

  /// What reacts in it, from the lowest to the highest.
  final List<TextArea> areas;

  /// The height of each line, whatever letters it has.
  final StrutStyle strut;

  /// The room on each side of the paragraph. An area that reaches further than
  /// its letters is only found inside of the box, and so needs it here, and not
  /// around.
  final double sides;

  @override
  Widget build(BuildContext context) {
    final written = text.toPlainText();
    return Semantics(
      // An empty one has nothing to be read.
      container: written.isNotEmpty,
      label: written.isEmpty ? null : written,
      child: _Paragraph(
        text: text,
        strut: strut,
        sides: sides,
        children: [for (final area in areas) _AreaPlace(area)],
      ),
    );
  }
}

class _Paragraph extends MultiChildRenderObjectWidget {
  const _Paragraph({
    required this.text,
    required this.strut,
    required this.sides,
    required super.children,
  });

  final TextSpan text;
  final StrutStyle strut;
  final double sides;

  @override
  RenderTextWithAreas createRenderObject(BuildContext context) {
    return RenderTextWithAreas(
      text,
      strut: strut,
      sides: sides,
      metrics: TerminalTheme.of(context).metrics,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTextWithAreas renderObject,
  ) {
    renderObject
      ..update(text, strut: strut)
      ..sides = sides
      ..metrics = TerminalTheme.of(context).metrics;
  }
}

/// Keeps the pieces of [area] while it is in the paragraph, and draws it.
class _AreaPlace extends StatefulWidget {
  const _AreaPlace(this.area);

  final TextArea area;

  @override
  State<_AreaPlace> createState() => _AreaPlaceState();
}

class _AreaPlaceState extends State<_AreaPlace> {
  final ValueNotifier<List<Rect>> _pieces = ValueNotifier(const []);

  @override
  void dispose() {
    _pieces.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AreaData(
      area: widget.area,
      pieces: _pieces,
      child: widget.area.builder(context, _pieces),
    );
  }
}

/// Tells the paragraph what its child is drawn for.
class _AreaData extends ParentDataWidget<TextAreaParentData> {
  const _AreaData({
    required this.area,
    required this.pieces,
    required super.child,
  });

  final TextArea area;
  final ValueNotifier<List<Rect>> pieces;

  @override
  Type get debugTypicalAncestorWidgetClass => TextWithAreas;

  @override
  void applyParentData(RenderObject renderObject) {
    if (renderObject.parentData case final TextAreaParentData data) {
      final isSame = data.pieces == pieces && data.isWhere(area);
      data
        ..area = area
        ..pieces = pieces;
      if (!isSame) {
        renderObject.parent?.markNeedsLayout();
      }
    }
  }
}
