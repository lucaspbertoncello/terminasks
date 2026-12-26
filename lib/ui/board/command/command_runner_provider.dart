import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/command/command_runner.dart';

/// Does what is typed in the command line.
final Provider<CommandRunner> commandRunnerProvider = Provider(
  CommandRunner.new,
);
