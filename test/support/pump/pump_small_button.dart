import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

import 'pump_themed.dart';

/// Shows a small button alone, at the top left of the screen, in a room as
/// wide as [maxWidth].
Future<void> pumpSmallButton(
  WidgetTester tester, {
  SmallButtonKind kind = SmallButtonKind.plain,
  Tone tone = Tone.dark,
  String label = 'excluir',
  String? semanticLabel,
  VoidCallback? onPressed,
  FocusNode? focusNode,
  bool opensList = false,
  bool? isExpanded,
  bool isChosen = false,
  double? maxWidth,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
        child: SmallButton(
          label: label,
          kind: kind,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          opensList: opensList,
          isExpanded: isExpanded,
          isChosen: isChosen,
          onPressed: onPressed ?? () {},
        ),
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}
