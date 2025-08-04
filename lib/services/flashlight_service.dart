import 'package:torch_light/torch_light.dart';
import 'dart:async';

class FlashlightService {
  static final FlashlightService _instance = FlashlightService._internal();
  factory FlashlightService() => _instance;
  FlashlightService._internal();

  Timer? _flashTimer;
  bool _isFlashing = false;

  bool get isFlashing => _isFlashing;

  Future<void> flash(int durationMicroseconds) async {
    try {
      // Always stop any current flashing first
      await stopFlash();

      // Check if torch is available
      bool isTorchAvailable = await TorchLight.isTorchAvailable();
      if (!isTorchAvailable) {
        print('Torch not available on this device');
        return;
      }

      // Turn on the flashlight
      await TorchLight.enableTorch();
      _isFlashing = true;

      // Set timer to turn off after duration
      _flashTimer = Timer(Duration(microseconds: durationMicroseconds), () async {
        // Only stop if this timer hasn't been cancelled (avoid stopping a newer flash)
        if (_flashTimer != null) {
          await stopFlash();
        }
      });
    } catch (e) {
      print('Error controlling flashlight: $e');
      _isFlashing = false;
    }
  }

  Future<void> stopFlash() async {
    try {
      _flashTimer?.cancel();
      _flashTimer = null;

      if (_isFlashing) {
        await TorchLight.disableTorch();
        _isFlashing = false;
      }
    } catch (e) {
      print('Error stopping flashlight: $e');
    }
  }
}
