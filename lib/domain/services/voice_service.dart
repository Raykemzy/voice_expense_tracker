import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'package:voice_expense_tracker/core/errors/app_errors.dart';
import 'package:voice_expense_tracker/core/result/result.dart';

/// Provider for the voice service.
final voiceServiceProvider = Provider<VoiceService>((ref) {
  return VoiceService(AudioRecorder());
});

/// Service responsible for handling audio recording and permissions.
class VoiceService {
  VoiceService(this._audioRecorder);

  final AudioRecorder _audioRecorder;
  String? _currentPath;

  /// Requests microphone permission manually if needed.
  Future<Result<bool>> requestPermission() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        return const Success(true);
      }
      return const Failure(PermissionDeniedError());
    } catch (e) {
      if (e is AppError) return Failure(e);
      return Failure(UnexpectedError(cause: e));
    }
  }

  /// Starts recording audio to a temporary file.
  Future<Result<void>> startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        _currentPath = '${tempDir.path}/expense_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        // High quality M4A recording which is widely supported
        const config = RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        );

        await _audioRecorder.start(config, path: _currentPath!);
        return const Success(null);
      } else {
        return const Failure(PermissionDeniedError());
      }
    } catch (e) {
      return Failure(RecordingError(cause: e));
    }
  }

  /// Stops recording and returns the file path.
  Future<Result<String>> stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      if (path != null && File(path).existsSync()) {
        return Success(path);
      }
      // Fallback to cached path if stop() implies completion but returned null
      if (_currentPath != null && File(_currentPath!).existsSync()) {
        return Success(_currentPath!);
      }
      return const Failure(RecordingError(message: 'Recording generated no file'));
    } catch (e) {
      return Failure(RecordingError(cause: e));
    }
  }

  /// Cancels an ongoing recording and discards the file.
  Future<Result<void>> cancelRecording() async {
    try {
      if (await _audioRecorder.isRecording()) {
         await _audioRecorder.stop();
      }
      if (_currentPath != null) {
        final file = File(_currentPath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      }
      _currentPath = null;
      return const Success(null);
    } catch (e) {
      return Failure(RecordingError(cause: e));
    }
  }

  /// Returns a stream of current amplitude (loudness) for UI visualizers.
  Stream<Amplitude> getAmplitudeStream() {
    return _audioRecorder.onAmplitudeChanged(const Duration(milliseconds: 100));
  }
  
  /// Dipose the underlying recorder when done.
  void dispose() {
    _audioRecorder.dispose();
  }
}
