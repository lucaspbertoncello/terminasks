import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// A process that runs nothing: the test says when it begins and ends.
final class FakeProcess implements Process {
  /// Creates the process of [command], the program with its arguments.
  ///
  /// It writes [output] and [error]. With [isBroken], its input and its outputs
  /// fail when they are used.
  FakeProcess(
    this.command, {
    this.isBroken = false,
    this.output = '',
    this.error = '',
  });

  /// The program and its arguments.
  final List<String> command;

  /// Whether its input and its outputs fail.
  final bool isBroken;

  /// All that it writes in its output.
  final String output;

  /// All that it writes in its output of errors.
  final String error;

  /// All that was written in its input.
  final List<int> input = [];

  /// How many times it was asked to close.
  int kills = 0;

  /// Whether nothing else will be written in its input.
  bool isInputClosed = false;

  /// How many of its two outputs were read to the end.
  int outputsRead = 0;

  final Completer<int> _exit = Completer();

  /// Ends it with [code].
  void end(int code) => _exit.complete(code);

  @override
  Future<int> get exitCode => _exit.future;

  @override
  int get pid => 1;

  @override
  late final IOSink stdin = IOSink(_Input(this));

  @override
  late final Stream<List<int>> stdout = _written(output);

  @override
  late final Stream<List<int>> stderr = _written(error);

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    kills++;
    return true;
  }

  /// The bytes of [text] in two pieces, the first with only one byte: a letter
  /// may come cut in the middle.
  Stream<List<int>> _written(String text) async* {
    final bytes = utf8.encode(text);
    yield [...bytes.take(1)];
    if (isBroken) {
      throw const FileSystemException('The output is broken');
    }
    yield [...bytes.skip(1)];
    outputsRead++;
  }
}

final class _Input implements StreamConsumer<List<int>> {
  _Input(this._process);

  final FakeProcess _process;

  @override
  Future<void> addStream(Stream<List<int>> stream) {
    return stream.forEach(_process.input.addAll);
  }

  @override
  Future<void> close() async {
    _process.isInputClosed = true;
    if (_process.isBroken) {
      throw const SocketException('The input is broken');
    }
  }
}
