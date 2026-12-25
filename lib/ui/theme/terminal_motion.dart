import 'package:flutter/animation.dart';

/// How long each movement of the app takes, and its curve.
final class TerminalMotion {
  /// Creates the durations; all of them are zero when motion is reduced.
  const TerminalMotion({required this.isReduced});

  /// Whether everything takes its place at once, as the person chose.
  final bool isReduced;

  /// The colors of what is under the mouse.
  Duration get hover => _milliseconds(140);

  /// The ground and the border of a button.
  Duration get button => _milliseconds(160);

  /// The ground of the mode block in the status bar.
  Duration get modeGround => _milliseconds(200);

  /// The grounds of the app when the tone changes.
  Duration get toneGround => _milliseconds(300);

  /// The knob of the tone switch.
  Duration get toneKnob => _milliseconds(320);

  /// The mark of the open day, from one day to another.
  Duration get dayIndicator => _milliseconds(360);

  /// The colors of the tab of a day under the mouse.
  Duration get dayHover => _milliseconds(200);

  /// The border of a column when the tone changes.
  Duration get columnBorder => _milliseconds(200);

  /// The arrow of the button that moves a card.
  Duration get moveArrow => _milliseconds(200);

  /// The light of the button that takes the filters away.
  Duration get clearFilters => _milliseconds(200);

  /// The arrow of what opens a list.
  Duration get expandArrow => _milliseconds(200);

  /// Each step of the spark of a fuse, which jumps from one to the next.
  Duration get sparkStep => _milliseconds(40);

  /// The colors of a line of a list.
  Duration get option => _milliseconds(120);

  /// A list that opens.
  Duration get popover => _milliseconds(160);

  /// The calendar of the board that opens.
  Duration get calendarIn => _milliseconds(240);

  /// A notice that arrives.
  Duration get toastIn => _milliseconds(280);

  /// A notice that leaves.
  Duration get toastOut => _milliseconds(220);

  /// The ground of a block of the agenda, and the look of its box.
  Duration get blockGround => _milliseconds(140);

  /// The ring around a block of the agenda.
  Duration get blockRing => _milliseconds(160);

  /// The inside of the box of a block, when the task is done.
  Duration get boxFill => _milliseconds(180);

  /// The grip at the foot of a block that shows.
  Duration get gripIn => _milliseconds(140);

  /// The marker of the view switcher, from one view to another.
  Duration get viewSlide => _milliseconds(340);

  /// The box that pops when a task is completed.
  Duration get checkPop => _milliseconds(300);

  /// The agenda that takes the place of the board.
  Duration get agendaIn => _milliseconds(300);

  /// The cursor of the keyboard, from one card to another.
  Duration get cursorSlide => _milliseconds(200);

  /// The cursor of the keyboard, when it goes away.
  Duration get cursorFade => _milliseconds(160);

  /// The dark ground behind a form that opens.
  Duration get backdropIn => _milliseconds(260);

  /// The dark ground behind a form that closes.
  Duration get backdropOut => _milliseconds(220);

  /// A form that opens.
  Duration get dialogIn => _milliseconds(280);

  /// A form that closes.
  Duration get dialogOut => _milliseconds(170);

  /// The help that opens.
  Duration get helpIn => _milliseconds(260);

  /// The curve of colors: the `ease` of CSS.
  Curve get soft => Curves.ease;

  /// The curve of what changes place: leaves fast and lands slowly.
  Curve get glide => const Cubic(0.16, 1, 0.3, 1);

  /// The curve of what goes a little past its place and comes back.
  Curve get back => const Cubic(0.34, 1.42, 0.64, 1);

  /// The curve of the cursor of the keyboard, and of what scrolls with it.
  Curve get follow => const Cubic(0.2, 0.8, 0.2, 1);

  /// The curve of what goes away: leaves slowly and ends fast.
  Curve get leave => const Cubic(0.4, 0, 1, 1);

  Duration _milliseconds(int milliseconds) {
    return isReduced ? Duration.zero : Duration(milliseconds: milliseconds);
  }
}
