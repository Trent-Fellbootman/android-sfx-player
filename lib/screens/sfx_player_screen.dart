import 'package:flutter/material.dart';
import '../services/sfx_manager.dart';
import '../services/theme_service.dart';
import '../models/sfx_item.dart';
import '../widgets/sfx_gallery.dart';
import 'create_sfx_screen.dart';
import 'edit_sfx_screen.dart';

class SfxPlayerScreen extends StatefulWidget {
  const SfxPlayerScreen({super.key});

  @override
  State<SfxPlayerScreen> createState() => _SfxPlayerScreenState();
}

class _SfxPlayerScreenState extends State<SfxPlayerScreen> {
  final SfxManager _sfxManager = SfxManager();
  final ThemeService _themeService = ThemeService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Request permissions
    await _requestPermissions();

    // Load SFX items
    await _sfxManager.loadSfxItems();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _requestPermissions() async {
    // Modern file_picker, image_picker, and torch_light packages handle permissions automatically
    // No explicit runtime permissions needed for this app
  }

  void _onSfxSelected(SfxItem sfx) {
    _sfxManager.selectSfx(sfx);
  }

  Future<void> _onSfxDeleted(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete SFX'),
        content: const Text('Are you sure you want to delete this SFX item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _sfxManager.removeSfxItem(id);
    }
  }

  Future<void> _createNewSfx() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const CreateSfxScreen()));
  }

  Future<void> _editSfx(SfxItem sfx) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EditSfxScreen(sfxItem: sfx)),
    );
  }

  Future<void> _playSelectedSfx() async {
    try {
      await _sfxManager.playSelectedSfx();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error playing SFX: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ListenableBuilder(
      listenable: _sfxManager,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('SFX Player'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            actions: [
              ListenableBuilder(
                listenable: _themeService,
                builder: (context, child) {
                  return IconButton(
                    onPressed: _themeService.toggleTheme,
                    icon: Icon(_themeService.themeIcon),
                    tooltip: 'Theme: ${_themeService.themeModeDisplayName}',
                  );
                },
              ),
              IconButton(
                onPressed: _createNewSfx,
                icon: const Icon(Icons.add),
                tooltip: 'Add SFX',
              ),
            ],
          ),
          body: Column(
            children: [
              // Selected SFX info
              if (_sfxManager.selectedSfx != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).highlightColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).highlightColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selected SFX:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _sfxManager.selectedSfx!.name,
                        style: const TextStyle(fontSize: 18),
                      ),
                      if (_sfxManager.selectedSfx!.hasLightFx) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.flash_on,
                              size: 16,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Light FX: ${_sfxManager.selectedSfx!.lightDurationMs}ms',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        if (_sfxManager.selectedSfx!.lightDelayMs > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.timelapse,
                                size: 16,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Light FX: ${_sfxManager.selectedSfx!.lightDelayMs}ms',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),

              // SFX Gallery
              Expanded(
                child: SfxGallery(
                  sfxItems: _sfxManager.sfxItems,
                  selectedSfx: _sfxManager.selectedSfx,
                  onSfxSelected: _onSfxSelected,
                  onSfxDeleted: _onSfxDeleted,
                  onSfxEdit: _editSfx,
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed:
                      _sfxManager.selectedSfx != null && !_sfxManager.isPlaying
                      ? _playSelectedSfx
                      : _sfxManager.isPlaying
                      ? () => _sfxManager.stopPlayback()
                      : null,
                  icon: Icon(
                    _sfxManager.isPlaying ? Icons.stop : Icons.play_arrow,
                    size: 28,
                  ),
                  label: Text(
                    _sfxManager.isPlaying
                        ? 'Stop SFX'
                        : _sfxManager.selectedSfx != null
                        ? 'Play SFX'
                        : 'Select an SFX to play',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _sfxManager.isPlaying
                        ? Colors.red
                        : Theme.of(context).highlightColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _sfxManager.dispose();
    super.dispose();
  }
}
