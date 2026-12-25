import 'dart:async';
import 'dart:io';

/// A process that runs nothing: the test says when it begins and ends.
final class FakeProcess implements Process {
  /// Creates the process of [command], the program with its arguments.
  ///
  /// With [isBroken], its input and its outputs fail when they are used.
  FakeProcess(this.command, {this.isBroken = false});

  /// The program and its arguments.
  final List<String> command;

  /// Whether its input and its outputs fail.
  final bool isBroken;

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
  late final Stream<List<int>> stdout = _output();

  @override
  late final Stream<List<int>> stderr = _output();

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    kills++;
    return true;
  }

  Stream<List<int>> _output() async* {
    yield [1];
    if (isBroken) {
      throw const FileSystemException('The output is broken');
    }
    yield [2];
    outputsRead++;
  }
}

final class _Input implements StreamConsumer<List<int>> {
  _Input(this._process);

  final FakeProcess _process;

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain();

  @override
  Future<void> close() async {
    _process.isInputClosed = true;
    if (_process.isBroken) {
      throw const SocketException('The input is broken');
    }
  }
}
