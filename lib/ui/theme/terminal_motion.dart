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

  /// The menu of a link that opens.
  Duration get linkMenuIn => _milliseconds(140);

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

  /// The agenda, or the heatmap, that takes the place of another view.
  Duration get viewIn => _milliseconds(300);

  /// The cursor of the keyboard, from one card to another.
  Duration get cursorSlide => _milliseconds(200);

  /// The cursor of the keyboard, when it goes away.
  Duration get cursorFade => _milliseconds(160);

  /// A list that a key scrolls, up to where it goes.
  Duration get keyScroll => _milliseconds(100);

  /// The cards that make room for another one, or close the room it left.
  Duration get makeRoom => _milliseconds(320);

  /// What a card that comes in waits, while the others make room for it.
  Duration get cardInDelay => _milliseconds(140);

  /// A card that comes in, after [cardInDelay].
  Duration get cardIn => _milliseconds(440);

  /// A card that goes away.
  Duration get cardOut => _milliseconds(200);

  /// The look of a card that is lifted from the board, or put back on it.
  Duration get lift => _milliseconds(240);

  /// The cards that make room for the one that is dragged.
  Duration get dragRoom => _milliseconds(240);

  /// A card that was let go, down to its place.
  Duration get drop => _milliseconds(280);

  /// A column that does not take the card that is dragged.
  Duration get dimColumn => _milliseconds(240);

  /// The box of a task that was just done.
  Duration get checkPop => _milliseconds(300);

  /// The cards of a day that gives its place to another one.
  Duration get dayOut => _milliseconds(140);

  /// What the cards of the new day wait, while the ones of before go away.
  Duration get dayInDelay => _milliseconds(130);

  /// A card of the new day that comes in.
  Duration get dayIn => _milliseconds(380);

  /// How much later the cards of a column come in than the ones of the column
  /// before it.
  Duration get dayInColumnStep => _milliseconds(34);

  /// How much later a card of the new day comes in than the one above it.
  Duration get dayInRowStep => _milliseconds(26);

  /// What the text of an empty column waits, on a new day.
  Duration get emptyTextInDelay => _milliseconds(80);

  /// The text of an empty column, after [emptyTextInDelay].
  Duration get emptyTextIn => _milliseconds(320);

  /// The seven days of another week.
  Duration get weekIn => _milliseconds(320);

  /// Each cell of the number of a new day.
  Duration get digitIn => _milliseconds(240);

  /// How much later a cell of the number comes in than the one beside it or
  /// above it.
  Duration get digitInStep => _milliseconds(15);

  /// What the text beside the number of a new day waits.
  Duration get dateTextInDelay => _milliseconds(60);

  /// The text beside the number of a new day, after [dateTextInDelay].
  Duration get dateTextIn => _milliseconds(300);

  /// The jump of the tab of a day that got a task.
  Duration get tabPulse => _milliseconds(460);

  /// A card that flies to another day.
  Duration get flyAway => _milliseconds(660);

  /// How much later each open card flies away than the one before it, when the
  /// day turns.
  Duration get flyAwayStep => _milliseconds(55);

  /// What the late cards wait, once the ones of the new day began to come in.
  Duration get flyInDelay => _milliseconds(260);

  /// A late card that comes from the tab of the new day, after [flyInDelay].
  Duration get flyIn => _milliseconds(640);

  /// How much later each late card comes than the one before it.
  Duration get flyInStep => _milliseconds(70);

  /// The ring around a late card that just came, until it is gone.
  Duration get lateRing => _milliseconds(900);

  /// The dark ground behind a form that opens.
  Duration get backdropIn => _milliseconds(260);

  /// The dark ground behind a form that closes.
  Duration get backdropOut => _milliseconds(220);

  /// A form that opens.
  Duration get dialogIn => _milliseconds(280);

  /// A form that closes.
  Duration get dialogOut => _milliseconds(170);

  /// A panel of a layer that opens: the help, the categories, the routines and
  /// the copies.
  Duration get layerPanelIn => _milliseconds(260);

  /// The panel of the notes that opens.
  Duration get panelIn => _milliseconds(260);

  /// A note that opens in the panel, or the list that comes back.
  Duration get pageIn => _milliseconds(200);

  /// A day of the heatmap that is lit, from half seen to whole.
  Duration get cellLight => _milliseconds(250);

  /// The line inside a day of the heatmap that is lit.
  Duration get cellLine => _milliseconds(160);

  /// A day of the heatmap that comes in, from nothing to its size.
  Duration get cellIn => _milliseconds(500);

  /// How much later each week of the heatmap comes in than the one before.
  Duration get cellInStep => _milliseconds(11);

  /// How long the mark of today in the heatmap is lit, and then out.
  Duration get todayBlink => _milliseconds(600);

  /// The curve of colors: the `ease` of CSS.
  Curve get soft => Curves.ease;

  /// The curve of what changes place: leaves fast and lands slowly.
  Curve get glide => const Cubic(0.16, 1, 0.3, 1);

  /// The curve of what goes away: starts slowly and leaves fast.
  Curve get leave => const Cubic(0.4, 0, 1, 1);

  /// The curve of what jumps: goes a little past the end and comes back.
  Curve get back => const Cubic(0.34, 1.42, 0.64, 1);

  /// The curve of what flies to another day: speeds up, and slows down at the
  /// end.
  Curve get away => const Cubic(0.5, 0, 0.35, 1);

  /// The curve of what arrives from another day: leaves fast and lands slowly,
  /// a little sooner than [glide].
  Curve get arrive => const Cubic(0.2, 0.8, 0.3, 1);

  /// The curve of the cursor of the keyboard, and of what scrolls with it.
  Curve get follow => const Cubic(0.2, 0.8, 0.2, 1);

  Duration _milliseconds(int milliseconds) {
    return isReduced ? Duration.zero : Duration(milliseconds: milliseconds);
  }
}
