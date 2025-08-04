import 'package:audioplayers/audioplayers.dart';
import 'dart:io';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlayingId;

  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingId => _currentlyPlayingId;

  Future<void> playAudio(String audioPath, String sfxId) async {
    try {
      // Stop current audio if playing
      if (_isPlaying) {
        await stopAudio();
      }

      // Play the new audio
      final file = File(audioPath);
      if (await file.exists()) {
        await _audioPlayer.play(DeviceFileSource(audioPath));
        _isPlaying = true;
        _currentlyPlayingId = sfxId;

        // Listen for completion
        _audioPlayer.onPlayerComplete.listen((_) {
          _isPlaying = false;
          _currentlyPlayingId = null;
        });
      } else {
        throw Exception('Audio file not found: $audioPath');
      }
    } catch (e) {
      print('Error playing audio: $e');
      _isPlaying = false;
      _currentlyPlayingId = null;
      rethrow;
    }
  }

  Future<void> stopAudio() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _currentlyPlayingId = null;
    } catch (e) {
      print('Error stopping audio: $e');
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
