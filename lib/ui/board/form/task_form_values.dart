import 'package:flutter/foundation.dart';

/// Tells the states of a form apart by what is in them.
@immutable
mixin TaskFormValues {
  /// Everything that the state holds.
  Record get values;

  @override
  bool operator ==(Object other) =>
      other is TaskFormValues && other.values == values;

  @override
  int get hashCode => values.hashCode;

  @override
  String toString() => 'TaskFormState$values';
}
