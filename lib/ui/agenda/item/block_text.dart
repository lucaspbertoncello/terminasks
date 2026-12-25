// What is taken from the height of the frame of a block before the block is
// told apart from a short one, and before its lines are counted: the numbers of
// today's app, which counts from the hours of the block and not from its frame.
const double _gap = 3;
const double _leastTall = 34;
const double _around = 9;
const double _perLine = 17;

/// How the text of a block whose frame is [height] high is laid: whether the
/// block is short, with one line in the middle, and how many lines its title
/// may have.
({bool isShort, int lines}) blockText(double height) {
  final hours = height + _gap;
  final lines = ((hours - _around) / _perLine).floor();
  return (isShort: hours < _leastTall, lines: lines < 1 ? 1 : lines);
}
