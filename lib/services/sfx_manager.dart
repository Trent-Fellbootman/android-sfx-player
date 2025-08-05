import 'package:flutter/foundation.dart';
import '../models/sfx_item.dart';
import 'audio_service.dart';
import 'flashlight_service.dart';
import 'storage_service.dart';

class SfxManager extends ChangeNotifier {
  static final SfxManager _instance = SfxManager._internal();
  factory SfxManager() => _instance;
  SfxManager._internal();

  final AudioService _audioService = AudioService();
  final FlashlightService _flashlightService = FlashlightService();
  final StorageService _storageService = StorageService();

  List<SfxItem> _sfxItems = [];
  SfxItem? _selectedSfx;
  bool _isPlaying = false;

  List<SfxItem> get sfxItems => List.unmodifiable(_sfxItems);
  SfxItem? get selectedSfx => _selectedSfx;
  bool get isPlaying => _isPlaying;

  Future<void> loadSfxItems() async {
    _sfxItems = await _storageService.loadSfxItems();
    notifyListeners();
  }

  void selectSfx(SfxItem? sfx) {
    _selectedSfx = sfx;
    // Preload audio for instant playback
    if (sfx != null) {
      _audioService.preloadAudio(sfx.audioPath);
    }
    notifyListeners();
  }

  Future<void> addSfxItem(SfxItem item) async {
    await _storageService.addSfxItem(item);
    _sfxItems.add(item);
    notifyListeners();
  }

  Future<void> removeSfxItem(String id) async {
    await _storageService.removeSfxItem(id);
    _sfxItems.removeWhere((item) => item.id == id);

    // Deselect if the removed item was selected
    if (_selectedSfx?.id == id) {
      _selectedSfx = null;
    }

    notifyListeners();
  }

  Future<void> updateSfxItem(SfxItem updatedItem) async {
    await _storageService.updateSfxItem(updatedItem);
    final index = _sfxItems.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _sfxItems[index] = updatedItem;

      // Update selected item if it's the one being edited
      if (_selectedSfx?.id == updatedItem.id) {
        _selectedSfx = updatedItem;
      }

      notifyListeners();
    }
  }

  Future<void> playSelectedSfx() async {
    if (_selectedSfx == null) return;

    try {
      // Always stop current playback first (both audio and flashlight)
      await stopPlayback();

      _isPlaying = true;
      notifyListeners();

      // Start audio playback immediately
      await _audioService.playAudio(_selectedSfx!.audioPath, _selectedSfx!.id);

      // Start flashlight with delay if enabled
      if (_selectedSfx!.hasLightFx) {
        if (_selectedSfx!.lightDelayMicroseconds > 0) {
          // Wait for the specified delay, then start flashlight
          Future.delayed(
            Duration(microseconds: _selectedSfx!.lightDelayMicroseconds),
            () {
              _flashlightService.flash(_selectedSfx!.lightDurationMicroseconds);
            },
          );
        } else {
          // No delay, start flashlight immediately
          await _flashlightService.flash(
            _selectedSfx!.lightDurationMicroseconds,
          );
        }
      }

      // Note: Flashlight will automatically turn off after its duration
      // Don't force stop it here as it should respect the user-set duration

      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      print('Error playing SFX: $e');
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> stopPlayback() async {
    await _audioService.stopAudio();
    await _flashlightService.stopFlash();
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
