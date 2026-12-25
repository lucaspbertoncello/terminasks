import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:terminasks/app/sound/sound_device.dart';
import 'package:terminasks/app/sound/wav_samples.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:win32/win32.dart';

/// WAVE_MAPPER: the output that the person chose in Windows.
const int _waveMapper = 0xFFFFFFFF;

/// WHDR_DONE: Windows has finished with a header.
const int _headerDone = 1;

/// The samples of a sound in native memory.
typedef _NativeSamples = ({Pointer<Uint8> start, int length});

/// Keeps one copy of the [samples] in native memory, for all the outputs that
/// it opens. The copy comes from [allocator] and is never given back.
SoundDeviceOpener windowsSoundDevices(
  Map<AppSound, Uint8List> samples, {
  Allocator allocator = calloc,
}) {
  final copies = {
    for (final MapEntry(key: sound, value: bytes) in samples.entries)
      sound: _copied(bytes, allocator),
  };
  return () => _WindowsSoundDevice.open(copies, allocator);
}

_NativeSamples _copied(Uint8List bytes, Allocator allocator) {
  final start = allocator<Uint8>(bytes.length);
  start.asTypedList(bytes.length).setAll(0, bytes);
  return (start: start, length: bytes.length);
}

/// An output of Windows, through its `waveOut` functions.
final class _WindowsSoundDevice implements SoundDevice {
  _WindowsSoundDevice._(this._output, this._samples, this._allocator)
    : _header = _allocator<WAVEHDR>();

  /// Opens the output that the person chose, or gives null without one.
  static _WindowsSoundDevice? open(
    Map<AppSound, _NativeSamples> samples,
    Allocator allocator,
  ) {
    return using((arena) {
      const sampleBytes = soundChannels * soundBits ~/ 8;
      final format = arena<WAVEFORMATEX>();
      format.ref
        ..wFormatTag = WAVE_FORMAT_PCM
        ..nChannels = soundChannels
        ..nSamplesPerSec = soundHertz
        ..nAvgBytesPerSec = soundHertz * sampleBytes
        ..nBlockAlign = sampleBytes
        ..wBitsPerSample = soundBits
        ..cbSize = 0;
      final output = arena<Pointer>();
      final answer = waveOutOpen(
        output,
        _waveMapper,
        format,
        null,
        null,
        CALLBACK_NULL,
      );
      return answer == MMSYSERR_NOERROR
          ? _WindowsSoundDevice._(HWAVEOUT(output.value), samples, allocator)
          : null;
    }, allocator);
  }

  final HWAVEOUT _output;
  final Map<AppSound, _NativeSamples> _samples;
  final Allocator _allocator;

  /// What tells Windows where the samples are. While [_isLent], it is of
  /// Windows, which writes on it: it is neither changed nor given back.
  final Pointer<WAVEHDR> _header;
  bool _isLent = false;

  @override
  bool get isPlaying => _isLent && _header.ref.dwFlags & _headerDone == 0;

  @override
  bool play(AppSound sound) {
    final samples = _samples[sound];
    if (samples == null) {
      return true;
    }
    stop();
    if (_isLent) {
      return false;
    }
    _header.ref
      ..lpData = PSTR(samples.start.cast())
      ..dwBufferLength = samples.length
      ..dwFlags = 0
      ..dwLoops = 0;
    final size = sizeOf<WAVEHDR>();
    if (waveOutPrepareHeader(_output, _header, size) != MMSYSERR_NOERROR) {
      return false;
    }
    _isLent = true;
    if (waveOutWrite(_output, _header, size) == MMSYSERR_NOERROR) {
      return true;
    }
    _takeHeaderBack();
    return false;
  }

  @override
  void stop() {
    if (isPlaying) {
      waveOutReset(_output);
    }
    _takeHeaderBack();
  }

  @override
  void close() {
    stop();
    waveOutClose(_output);
    // An output that is gone may keep the header. Those bytes are lost: Windows
    // could still write on them.
    if (!_isLent) {
      _allocator.free(_header);
    }
  }

  void _takeHeaderBack() {
    if (_isLent) {
      _isLent =
          waveOutUnprepareHeader(_output, _header, sizeOf<WAVEHDR>()) !=
          MMSYSERR_NOERROR;
    }
  }
}
