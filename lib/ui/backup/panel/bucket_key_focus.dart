import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/shared/focus/focus_in_sight.dart';

/// The focus of the fields of the key, and of the two buttons where it stays
/// when what is wrong is in no field.
final class BucketKeyFocus {
  /// Creates the focus of the fields. What they do by themselves leaves the
  /// focus where it is while [_isTaken] says that it is somewhere else.
  BucketKeyFocus({required this._isTaken});

  final bool Function() _isTaken;

  final List<FocusNode> _fields = [
    for (final _ in BucketKeyField.values) FocusNode(),
  ];

  /// The focus of `guardar`.
  final FocusNode save = FocusNode();

  /// The focus of `esquecer`.
  final FocusNode forget = FocusNode();

  /// Where the focus of `guardar` waits for the answer: Enter does nothing
  /// there.
  final FocusNode waiting = FocusNode();

  // The one of the two that was asked last.
  late FocusNode _asked = save;

  // How many times what is wrong was told: only the last one takes the focus.
  int _told = 0;

  /// The focus of [field].
  FocusNode of(BucketKeyField field) => _fields[field.index];

  /// Gives the focus to [field] and brings it into sight.
  void goTo(BucketKeyField field) {
    if (!_isTaken()) {
      giveFocusInSight(of(field));
    }
  }

  /// Hears that `guardar` was asked, which answers to nothing until the vault
  /// does. Left there, its focus would go back to where it was before, and that
  /// may be `esquecer`.
  void askToSave() {
    _asked = save;
    if (save.hasPrimaryFocus) {
      waiting.requestFocus();
    }
  }

  /// Hears that `esquecer` was asked.
  void askToForget() => _asked = forget;

  /// Gives the focus to the field of [problem], or to the button that was asked
  /// last when it is in none.
  Future<void> goToProblem(KeyProblem problem) async {
    final told = ++_told;
    if (problem.field case final field?) {
      goTo(field);
      return;
    }
    // `guardar` takes no focus until it answers again.
    await WidgetsBinding.instance.endOfFrame;
    if (told == _told && !_isTaken()) {
      giveFocusInSight(_asked);
    }
  }

  /// Lets everything go.
  void dispose() {
    _told++;
    for (final node in [..._fields, save, forget, waiting]) {
      node.dispose();
    }
  }
}
