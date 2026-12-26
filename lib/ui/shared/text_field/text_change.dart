import 'dart:math';

import 'package:flutter/services.dart';

/// What a change did to the text of a field: the units of the old text from
/// `start` up to `end` gave place to `inserted`, which ends at the cursor.
typedef TextChange = ({int start, int end, String inserted});

/// What took the field from [before] to [after].
TextChange textChange(TextEditingValue before, TextEditingValue after) {
  final (old, now) = (before.text, after.text);
  final TextEditingValue(selection: replaced) = before;
  final cursor = after.selection.isValid ? after.selection.end : now.length;
  var end = now.length;
  var oldEnd = old.length;
  while (end > cursor && oldEnd > 0 && now[end - 1] == old[oldEnd - 1]) {
    end--;
    oldEnd--;
  }
  // Two emojis may begin with the same half: what was selected did not stay.
  final most = min(oldEnd, replaced.isValid ? replaced.start : oldEnd);
  var start = 0;
  while (start < most && start < end && now[start] == old[start]) {
    start++;
  }
  return (start: start, end: oldEnd, inserted: now.substring(start, end));
}
