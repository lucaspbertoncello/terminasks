import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Asks the app whether it may end, as the system does when the person closes
/// the window. Its answer enters the returned list when it comes.
List<AppExitResponse> askToClose(WidgetTester tester) {
  final answers = <AppExitResponse>[];
  unawaited(tester.binding.handleRequestAppExit().then(answers.add));
  return answers;
}
