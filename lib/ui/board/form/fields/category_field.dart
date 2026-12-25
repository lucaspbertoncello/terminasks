import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_choices.dart';
import 'package:terminasks/ui/board/form/fields/category_swatch.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';
import 'package:terminasks/ui/board/form/pickers/category_picker.dart';
import 'package:terminasks/ui/shared/keys/hear_keys.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The category of the task, as a button that shows its color and its name and
/// opens the list of all of them, with a search.
class CategoryField extends StatefulWidget {
  /// Creates the field of [category].
  const CategoryField({
    required this.category,
    required this.categories,
    required this.isOpen,
    required this.onShow,
    required this.onCategory,
    required this.onCreate,
    super.key,
  });

  /// The category of the form; null when the task has none.
  final Category? category;

  /// Every category.
  final List<Category> categories;

  /// Whether the list is open.
  final bool isOpen;

  /// Asks for the list to be open, or to close.
  final void Function({required bool isOpen}) onShow;

  /// Hears the category that is chosen; null is none.
  final ValueChanged<Category?> onCategory;

  /// Creates a category for the task, and says whether it could.
  final Future<bool> Function(String name) onCreate;

  @override
  State<CategoryField> createState() => _CategoryFieldState();
}

class _CategoryFieldState extends State<CategoryField> {
  static const double _listMinWidth = 280;

  // Below the field, for the list to open there.
  static const double _roomNeeded = 300;

  final FocusNode _button = FocusNode();
  final FocusNode _search = FocusNode(skipTraversal: true);

  @override
  void didUpdateWidget(CategoryField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOpen && !widget.isOpen && _search.hasFocus) {
      // Who closed it did not give the focus to anybody. Left alone, Flutter
      // would give it to the button.
      _search.unfocus();
    }
  }

  @override
  void dispose() {
    _button.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CategoryField(:category, :isOpen) = widget;
    return Popover(
      isOpen: isOpen,
      onClose: (reason) => reason == PopoverClose.escape
          ? _closeToButton()
          : widget.onShow(isOpen: false),
      minWidth: _listMinWidth,
      mayOpenUpwards: true,
      roomNeeded: _roomNeeded,
      panelKey: const ValueKey('picker'),
      builder: (_) => HearKeys(
        onKey: _leaveWithTab,
        child: CategoryPicker(
          categories: widget.categories,
          inUse: category,
          searchFocus: _search,
          onChoose: (category) {
            widget.onCategory(category);
            _closeToButton();
          },
          onCreate: widget.onCreate,
          onCreated: _closeToButton,
        ),
      ),
      child: HearKeys(
        onKey: _openWithArrow,
        child: PickerButton(
          semanticLabel: 'Categoria: ${category?.name ?? noCategoryName}',
          isOpen: isOpen,
          focusNode: _button,
          onPressed: () => widget.onShow(isOpen: !isOpen),
          child: _Face(category),
        ),
      ),
    );
  }

  void _closeToButton() {
    _button.requestFocus();
    widget.onShow(isOpen: false);
  }

  KeyEventResult _openWithArrow(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.arrowDown ||
        event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    widget.onShow(isOpen: true);
    return KeyEventResult.handled;
  }

  /// Tab closes the list and goes on from the button.
  KeyEventResult _leaveWithTab(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.tab || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    _closeToButton();
    if (HardwareKeyboard.instance.isShiftPressed) {
      _button.previousFocus();
    } else {
      _button.nextFocus();
    }
    return KeyEventResult.handled;
  }
}

/// The color and the name of a category.
class _Face extends StatelessWidget {
  const _Face(this.category);

  static const double _gap = 10;

  final Category? category;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final category = this.category;
    return Row(
      children: [
        CategorySwatch(category, room: PickerButton.roomOf(metrics)),
        SizedBox(width: metrics.snap(_gap)),
        Flexible(
          child: Text(
            key: const ValueKey('name'),
            category?.name.toLowerCase() ?? noCategoryName,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: typography.body.copyWith(
              color: category == null ? colors.fg3 : colors.fg,
            ),
          ),
        ),
      ],
    );
  }
}
