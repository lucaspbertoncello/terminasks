import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/filters/filter_box.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';
import 'package:terminasks/ui/shared/field_box/field_tap_area.dart';
import 'package:terminasks/ui/shared/key_cap/key_cap.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/scroll/shown_whole.dart';
import 'package:terminasks/ui/shared/text_field/show_text.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The search of the day: the key that goes there and the field, in a box.
class SearchField extends StatefulWidget {
  /// Creates the search over [text].
  const SearchField({
    required this.text,
    required this.focusNode,
    required this.onSearch,
    required this.onLeave,
    super.key,
  });

  /// The words that are looked for.
  final String text;

  /// The focus of the field.
  final FocusNode focusNode;

  /// Hears each change that the person makes.
  final ValueChanged<String> onSearch;

  /// Hears Enter, which lets the field go.
  final VoidCallback onLeave;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  static const double _width = 220;

  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      _controller.show(widget.text);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return ShownWhole(
      child: FieldTapArea(
        key: const ValueKey('search'),
        focusNode: widget.focusNode,
        child: SizedBox(
          width: metrics.snap(_width),
          child: ListenableBuilder(
            listenable: widget.focusNode,
            builder: (_, _) => _SearchBox(widget, controller: _controller),
          ),
        ),
      ),
    );
  }
}

/// The box of the search, which shows whether the field has the focus.
class _SearchBox extends StatelessWidget {
  const _SearchBox(this.search, {required this.controller});

  static const double _side = 10;
  static const double _gap = 8;

  final SearchField search;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final inset = FilterBox.insetOf(metrics);
    return FieldBox(
      isFocused: search.focusNode.hasFocus,
      height: FilterBox.height,
      radius: TerminalCorners.panel,
      borderColor: colors.line,
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: inset),
            // The field already has its name.
            child: const ExcludeSemantics(
              child: KeyCap('/', key: ValueKey('key')),
            ),
          ),
          SizedBox(width: metrics.snap(_gap)),
          Expanded(
            child: Padding(
              key: const ValueKey('field'),
              padding: EdgeInsets.symmetric(vertical: inset),
              child: _Field(search, controller: controller),
            ),
          ),
        ],
      ),
    );
  }
}

/// The text of the search, which Esc and Enter leave.
class _Field extends StatelessWidget {
  const _Field(this.search, {required this.controller});

  final SearchField search;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return HearKeys(
      onKey: _leaveWithEsc,
      child: TerminalTextField(
        controller: controller,
        focusNode: search.focusNode,
        semanticLabel: 'buscar nas tarefas do dia',
        style: typography.smallField.copyWith(color: colors.fg),
        hint: 'buscar',
        onChanged: search.onSearch,
        onSubmitted: (_) => search.onLeave(),
      ),
    );
  }

  /// Esc clears what is written, if anything, and lets the field go.
  KeyEventResult _leaveWithEsc(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (controller.text.isNotEmpty) {
      controller.clear();
      search.onSearch('');
    }
    search.focusNode.unfocus();
    return KeyEventResult.handled;
  }
}
