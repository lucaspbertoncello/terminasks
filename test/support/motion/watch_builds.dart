import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes down the types of the widgets that are built again from now on, until
/// the test ends.
Set<Type> watchBuilds() {
  final built = <Type>{};
  debugOnRebuildDirtyWidget = (element, _) =>
      built.add(element.widget.runtimeType);
  addTearDown(() => debugOnRebuildDirtyWidget = null);
  return built;
}
