import 'package:flutter/widgets.dart';

/// The turn of [child] when Tab goes through the places around it, whatever
/// their positions on the screen: what scrolls below a fixed header is above it
/// for Flutter, which orders by what is drawn.
///
/// The places are ordered by a `FocusTraversalGroup` with an
/// `OrderedTraversalPolicy`. Each place is one too: Tab goes through all of it
/// before the next one, and it may have places inside.
class FocusPlace extends StatelessWidget {
  /// Creates the place number [index].
  const FocusPlace(this.index, {required this.child, super.key});

  /// Its turn: the lowest comes first.
  final int index;

  /// What has the focus in its turn.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalOrder(
      order: NumericFocusOrder(index.toDouble()),
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: child,
      ),
    );
  }
}
