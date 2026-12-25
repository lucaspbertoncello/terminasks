import 'package:flutter/widgets.dart';

/// A part of what an `OrderedTraversalPolicy` orders: Tab goes through all of
/// [child] before the part with the next number.
class TabPart extends StatelessWidget {
  /// Creates the part number [order] among the ones beside it.
  const TabPart(this.order, {required this.child, super.key});

  /// Its place among the parts, whatever the place on the screen.
  final double order;

  /// What is in the part. In it, Tab follows the order of reading.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: FocusTraversalGroup(child: child),
    );
  }
}
