import 'package:flutter_soloud/flutter_soloud.dart';
import 'dart:io';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  late final SoLoud _soloud;
  bool _isInitialized = false;
  bool _isPlaying = false;
  String? _currentlyPlayingId;
  SoundHandle? _currentHandle;

  // Cache for loaded audio sources
  final Map<String, AudioSource> _audioSourceCache = {};

  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingId => _currentlyPlayingId;

  /// Initialize the SoLoud audio engine
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _soloud = SoLoud.instance;
      await _soloud.init();
      _isInitialized = true;
      print('SoLoud initialized successfully');
    } catch (e) {
      print('Error initializing SoLoud: $e');
      rethrow;
    }
  }

  /// Preload audio for instant playback
  Future<void> preloadAudio(String audioPath) async {
    try {
      await _ensureInitialized();

      // Skip if already cached
      if (_audioSourceCache.containsKey(audioPath)) {
        return;
      }

      final file = File(audioPath);
      if (await file.exists()) {
        // Load the audio source and cache it
        final source = await _soloud.loadFile(audioPath);
        _audioSourceCache[audioPath] = source;
        print('Preloaded audio: $audioPath');
      } else {
        throw Exception('Audio file not found: $audioPath');
      }
    } catch (e) {
      print('Error preloading audio: $e');
      // Don't rethrow - preloading failure shouldn't break the app
    }
  }

  /// Play audio with ultra-low latency
  Future<void> playAudio(String audioPath, String sfxId) async {
    try {
      await _ensureInitialized();

      // Stop current audio if playing
      if (_isPlaying && _currentHandle != null) {
        await _soloud.stop(_currentHandle!);
        _isPlaying = false;
        _currentHandle = null;
      }

      final file = File(audioPath);
      if (!await file.exists()) {
        throw Exception('Audio file not found: $audioPath');
      }

      AudioSource source;

      // Use cached source if available, otherwise load it
      if (_audioSourceCache.containsKey(audioPath)) {
        source = _audioSourceCache[audioPath]!;
      } else {
        source = await _soloud.loadFile(audioPath);
        _audioSourceCache[audioPath] = source;
      }

      // Play the audio - this should be near-instant with SoLoud
      final handle = await _soloud.play(source);

      _currentHandle = handle;
      _isPlaying = true;
      _currentlyPlayingId = sfxId;

      print('Playing audio: $audioPath with handle: ${handle.id}');

      // Monitor for completion
      _monitorPlayback(handle);
    } catch (e) {
      print('Error playing audio: $e');
      _isPlaying = false;
      _currentlyPlayingId = null;
      _currentHandle = null;
      rethrow;
    }
  }

  /// Monitor playback completion
  void _monitorPlayback(SoundHandle handle) {
    // Check if the sound is still valid and playing
    Future.delayed(const Duration(milliseconds: 100), () async {
      try {
        if (_currentHandle?.id == handle.id && _isInitialized) {
          final isValid = _soloud.getIsValidVoiceHandle(handle);
          if (isValid) {
            // Still playing, check again
            _monitorPlayback(handle);
          } else {
            // Sound finished
            if (_currentHandle?.id == handle.id) {
              _isPlaying = false;
              _currentlyPlayingId = null;
              _currentHandle = null;
              print('Audio playback completed');
            }
          }
        }
      } catch (e) {
        // Handle might be invalid, stop monitoring
        if (_currentHandle?.id == handle.id) {
          _isPlaying = false;
          _currentlyPlayingId = null;
          _currentHandle = null;
        }
      }
    });
  }

  /// Stop current audio playback
  Future<void> stopAudio() async {
    try {
      if (_currentHandle != null && _isInitialized) {
        await _soloud.stop(_currentHandle!);
        print('Stopped audio playback');
      }
    } catch (e) {
      print('Error stopping audio: $e');
    } finally {
      _isPlaying = false;
      _currentlyPlayingId = null;
      _currentHandle = null;
    }
  }

  /// Clear cached audio sources to free memory
  Future<void> clearCache() async {
    try {
      for (final source in _audioSourceCache.values) {
        await _soloud.disposeSource(source);
      }
      _audioSourceCache.clear();
      print('Audio cache cleared');
    } catch (e) {
      print('Error clearing audio cache: $e');
    }
  }

  /// Dispose specific audio source from cache
  Future<void> disposeCachedAudio(String audioPath) async {
    try {
      final source = _audioSourceCache.remove(audioPath);
      if (source != null) {
        await _soloud.disposeSource(source);
        print('Disposed cached audio: $audioPath');
      }
    } catch (e) {
      print('Error disposing cached audio: $e');
    }
  }

  /// Ensure SoLoud is initialized before operations
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  /// Dispose the audio service
  Future<void> dispose() async {
    try {
      await stopAudio();
      await clearCache();

      if (_isInitialized) {
        _soloud.deinit();
        _isInitialized = false;
        print('SoLoud deinitialized');
      }
    } catch (e) {
      print('Error disposing AudioService: $e');
    }
  }
}
