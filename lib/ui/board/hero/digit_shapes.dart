import 'dart:ui';

/// The side of a cell of a digit of the date.
const double digitCell = 8;

/// The room between two cells.
const double digitGap = 1.25;

/// The rows of cells of each digit, from 0 to 9, as today's app draws them:
/// 5 wide and 7 high. See [cellCorners] for what each letter draws.
const List<List<String>> digitRows = [
  ['r###q', '#...#', '#...#', '#...#', '#...#', '#...#', 'L###J'],
  ['.r#..', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
  ['r###q', '....#', '....#', 'r###J', '#....', '#....', '#####'],
  ['####q', '....#', '....#', '.####', '....#', '....#', '####J'],
  ['#...#', '#...#', '#...#', 'L####', '....#', '....#', '....#'],
  ['#####', '#....', '#....', 'L###q', '....#', '....#', '####J'],
  ['r####', '#....', '#....', '####q', '#...#', '#...#', 'L###J'],
  ['#####', '....#', '....#', '....#', '....#', '....#', '....#'],
  ['r###q', '#...#', '#...#', '#####', '#...#', '#...#', 'L###J'],
  ['r###q', '#...#', '#...#', 'L####', '....#', '....#', '####J'],
];

/// The corners of what a cell of [code] draws, from its own top left.
///
/// `#` is a whole square. `r`, `q`, `L` and `J` are squares without the top
/// left, the top right, the bottom left and the bottom right corner, cut along
/// the diagonal. Any other code, as `.`, draws nothing.
List<Offset> cellCorners(String code) {
  const topLeft = Offset.zero;
  const topRight = Offset(digitCell, 0);
  const bottomLeft = Offset(0, digitCell);
  const bottomRight = Offset(digitCell, digitCell);
  return switch (code) {
    '#' => const [topLeft, topRight, bottomRight, bottomLeft],
    'r' => const [topRight, bottomRight, bottomLeft],
    'q' => const [topLeft, bottomRight, bottomLeft],
    'L' => const [topLeft, topRight, bottomRight],
    'J' => const [topLeft, topRight, bottomLeft],
    _ => const [],
  };
}
