import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';

/// Scrolls [controller] with the keys, as the browser does: the arrows, Page Up
/// and Page Down, Home and End, and Space when it is asked. With Shift, only
/// Space scrolls, backwards.
///
/// It rests where the physics of the area lets it, which is on a whole pixel in
/// a `TerminalScrollArea`. Who is around it hears a [UserScrollNotification], as
/// from the wheel.
class ScrollKeys {
  /// Creates the keys of what [controller] scrolls.
  ScrollKeys(this.controller);

  /// What a page is of what is seen.
  static const double page = 0.875;

  // What an arrow walks.
  static const double _line = 40;

  /// Who scrolls the content.
  final ScrollController controller;

  // The movement that is under way, and where it goes.
  Future<void>? _movement;
  double? _target;

  /// Scrolls when [event] is one of the keys, pressed or held. True: the key
  /// was used, even at an end, where nothing moves.
  bool handle(
    KeyEvent event, {
    required TerminalMotion motion,
    required bool isShift,
    bool takesSpace = false,
  }) {
    if (event is KeyUpEvent || !controller.hasClients) {
      return false;
    }
    final target = _targetOf(
      event.logicalKey,
      isShift: isShift,
      takesSpace: takesSpace,
    );
    if (target == null) {
      return false;
    }
    _scrollTo(target, motion);
    return true;
  }

  /// Where [key] takes the content, from where it is going; null when the key
  /// does not scroll.
  double? _targetOf(
    LogicalKeyboardKey key, {
    required bool isShift,
    required bool takesSpace,
  }) {
    final position = controller.position;
    final from = _target ?? position.pixels;
    final page = position.viewportDimension * ScrollKeys.page;
    return switch (key) {
      LogicalKeyboardKey.space when takesSpace =>
        isShift ? from - page : from + page,
      _ when isShift => null,
      LogicalKeyboardKey.arrowUp => from - _line,
      LogicalKeyboardKey.arrowDown => from + _line,
      LogicalKeyboardKey.pageUp => from - page,
      LogicalKeyboardKey.pageDown => from + page,
      LogicalKeyboardKey.home => position.minScrollExtent,
      LogicalKeyboardKey.end => position.maxScrollExtent,
      _ => null,
    };
  }

  void _scrollTo(double target, TerminalMotion motion) {
    final position = controller.position;
    final end = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (end != position.pixels) {
      position.didUpdateScrollDirection(
        end > position.pixels
            ? ScrollDirection.reverse
            : ScrollDirection.forward,
      );
    }
    if (motion.isReduced) {
      controller.jumpTo(end);
      return;
    }
    final movement = controller.animateTo(
      end,
      duration: motion.keyScroll,
      curve: motion.soft,
    );
    _movement = movement;
    _target = end;
    // It also ends when something else moves the content.
    movement.whenComplete(() {
      if (identical(_movement, movement)) {
        _target = null;
      }
    });
  }
}
