import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'dart:async';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlayingId;
  String? _preloadedAudioPath;
  StreamSubscription<void>? _completionSubscription;

  AudioService._internal() {
    // Configure for better performance
    _configurePlayer();
  }

  void _configurePlayer() {
    try {
      // Try low latency mode, fallback if not supported
      _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
    } catch (e) {
      print('Low latency mode not supported, using normal mode: $e');
    }

    // Set up completion listener once
    _completionSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _currentlyPlayingId = null;
    });
  }

  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingId => _currentlyPlayingId;

  // Preload audio for instant playback
  Future<void> preloadAudio(String audioPath) async {
    try {
      if (_preloadedAudioPath != audioPath) {
        final file = File(audioPath);
        if (await file.exists()) {
          await _audioPlayer.setSource(DeviceFileSource(audioPath));
          _preloadedAudioPath = audioPath;
        }
      }
    } catch (e) {
      print('Error preloading audio: $e');
    }
  }

  Future<void> playAudio(String audioPath, String sfxId) async {
    try {
      // Stop current audio if playing
      if (_isPlaying) {
        await stopAudio();
      }

      final file = File(audioPath);
      if (await file.exists()) {
        // Try preloaded path first for speed
        if (_preloadedAudioPath == audioPath) {
          // Audio is preloaded, just play
          await _audioPlayer.play(DeviceFileSource(audioPath));
        } else {
          // Load and play immediately
          await _audioPlayer.play(DeviceFileSource(audioPath));
          _preloadedAudioPath = audioPath;
        }

        _isPlaying = true;
        _currentlyPlayingId = sfxId;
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
    _completionSubscription?.cancel();
    _audioPlayer.dispose();
  }
}
