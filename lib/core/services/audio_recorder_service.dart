import 'dart:async';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

class AudioRecorderService {
  AudioRecorderService() : _recorder = AudioRecorder();

  final AudioRecorder _recorder;
  final _uuid = const Uuid();
  Timer? _timer;
  final _elapsedController = StreamController<int>.broadcast();
  int _seconds = 0;

  Stream<int> get elapsedStream => _elapsedController.stream;

  Future<String> start() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      throw Exception('Microphone permission denied.');
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/${_uuid.v4()}.m4a';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        bitRate: 128000,
      ),
      path: path,
    );
    _seconds = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds++;
      _elapsedController.add(_seconds);
    });
    return path;
  }

  Future<void> pause() => _recorder.pause();
  Future<void> resume() => _recorder.resume();

  Future<String?> stop() async {
    _timer?.cancel();
    _elapsedController.add(_seconds);
    return _recorder.stop();
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _elapsedController.close();
    await _recorder.dispose();
  }
}
