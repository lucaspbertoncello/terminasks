import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_choices.dart';
import 'package:terminasks/ui/board/form/pickers/category_choice_list.dart';
import 'package:terminasks/ui/board/form/pickers/category_search.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The search of the categories over the list of what it finds, where a new one
/// can be created.
///
/// The search has the focus all the time: a press on the list does not take it.
class CategoryPicker extends StatefulWidget {
  /// Creates the picker of [categories].
  const CategoryPicker({
    required this.categories,
    required this.inUse,
    required this.searchFocus,
    required this.onChoose,
    required this.onCreate,
    required this.onCreated,
    super.key,
  });

  /// Every category.
  final List<Category> categories;

  /// The category of the task; null when it has none.
  final Category? inUse;

  /// The focus of the search, which takes it as the picker opens.
  final FocusNode searchFocus;

  /// Hears what was chosen; null is `nenhuma`.
  final ValueChanged<Category?> onChoose;

  /// Creates a category with this name, and says whether it could.
  final Future<bool> Function(String name) onCreate;

  /// Hears that the new category is there.
  final VoidCallback onCreated;

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker> {
  static const double _gap = 4;

  final TextEditingController _search = TextEditingController();
  int _marked = 0;
  bool _isMarkedByMouse = false;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    // The focus arrives when the field is on the screen.
    widget.searchFocus.requestFocus();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  CategoryChoices get _choices {
    return categoryChoices(_search.text, widget.categories);
  }

  static int _countOf(CategoryChoices choices) {
    return choices.matches.length +
        (choices.hasNone ? 1 : 0) +
        (choices.newName == null ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final choices = _choices;
    return TextFieldTapRegion(
      child: HearKeys(
        onKey: _hearKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CategorySearch(
              key: const ValueKey('find'),
              controller: _search,
              focusNode: widget.searchFocus,
              onChanged: (_) => _mark(0),
            ),
            SizedBox(height: TerminalTheme.of(context).metrics.snap(_gap)),
            CategoryChoiceList(
              choices: choices,
              inUse: widget.inUse,
              // There may be fewer of them than when it was marked.
              marked: min(_marked, _countOf(choices) - 1),
              followsMark: !_isMarkedByMouse,
              onMark: (index) => _mark(index, isByMouse: true),
              onPress: _take,
            ),
          ],
        ),
      ),
    );
  }

  void _mark(int index, {bool isByMouse = false}) {
    setState(() {
      _marked = index;
      _isMarkedByMouse = isByMouse;
    });
  }

  KeyEventResult _hearKey(KeyEvent event) {
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (event is KeyUpEvent || (step == 0 && !isEnter(event))) {
      return KeyEventResult.ignored;
    }
    final count = _countOf(_choices);
    final marked = min(_marked, count - 1);
    if (step != 0) {
      _mark((marked + step) % count);
    } else if (event is KeyDownEvent) {
      _take(marked);
    }
    return KeyEventResult.handled;
  }

  /// Does what the line [index] says. Nothing more is asked while a category is
  /// being created.
  void _take(int index) {
    if (_isCreating) {
      return;
    }
    final choices = _choices;
    if (index < choices.matches.length) {
      widget.onChoose(choices.matches[index]);
    } else if (choices.newName case final name?) {
      _create(name);
    } else {
      widget.onChoose(null);
    }
  }

  /// When it cannot be created, the name is selected, to be written again.
  Future<void> _create(String name) async {
    _isCreating = true;
    final isCreated = await widget.onCreate(name);
    if (!mounted) {
      return;
    }
    _isCreating = false;
    if (isCreated) {
      widget.onCreated();
    } else {
      _search.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _search.text.length,
      );
    }
  }
}
