import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/board/layer/panel_focus.dart';

/// What is typed in the field of each text of the key, and the focus of the
/// field.
final class BucketKeyTexts {
  final List<TextEditingController> _texts = [
    for (final _ in BucketKeyField.values) _UntoldController(),
  ];
  final List<FocusNode> _focus = [
    for (final _ in BucketKeyField.values) FocusNode(),
  ];

  /// What is typed in [field].
  TextEditingController textOf(BucketKeyField field) => _texts[field.index];

  /// The focus of [field].
  FocusNode focusOf(BucketKeyField field) => _focus[field.index];

  /// The first field with nothing typed, or null when all have something.
  BucketKeyField? get firstEmpty {
    return BucketKeyField.values
        .where((field) => textOf(field).text.isEmpty)
        .firstOrNull;
  }

  /// Writes [name] as the bucket, unless something is written there.
  void writeBucket(String? name) {
    final bucket = textOf(BucketKeyField.bucket);
    if (name != null && bucket.text.isEmpty) {
      bucket.text = name;
    }
  }

  /// Gives the focus to [field] and brings it into sight.
  void goTo(BucketKeyField field) => giveFocusInSight(focusOf(field));

  /// Drops all that is typed.
  void clear() {
    for (final text in _texts) {
      text.clear();
    }
  }

  /// Lets everything go.
  void dispose() {
    for (final text in _texts) {
      text.dispose();
    }
    for (final node in _focus) {
      node.dispose();
    }
  }
}

/// A controller that does not tell what is typed in it: one of the texts is
/// secret, and Flutter writes the controller in the description of its field.
final class _UntoldController extends TextEditingController {
  @override
  String toString() => describeIdentity(this);
}
