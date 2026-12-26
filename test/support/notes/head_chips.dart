import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

/// The two buttons that the head of the list of notes has, under the names they
/// have in the files of today's app.
List<Widget> headChips() => [
  for (final (name, label) in const [
    ('newNote', '+ nota'),
    ('newFolder', '+ pasta'),
  ])
    SmallButton(
      key: ValueKey(name),
      label: label,
      kind: SmallButtonKind.head,
      onPressed: () {},
    ),
];
